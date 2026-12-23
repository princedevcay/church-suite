-- Church Suite: churches, members, computers, content, stats and audit.
-- security-baseline.yaml 0.1.0: CTL-AUTHZ-001 (row-level security by church,
-- default deny), CTL-AUTHZ-002 (roles), CTL-AUTHZ-003 (4 staff, 4 computers,
-- 2 seats, enforced here), CTL-AUTH-002 (owner actions need an authenticator),
-- CTL-DATA-001 (retention and deletion 30 days after a church leaves),
-- CTL-LOG-001 (security events).

create schema if not exists app;
revoke all on schema app from public;

-- Default deny: nothing is reachable by anon, and authenticated only gets
-- what is granted below.
alter default privileges in schema public revoke all on tables from anon, authenticated;
alter default privileges in schema public revoke all on functions from public, anon, authenticated;

-- Tables ---------------------------------------------------------------------

create table public.churches (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 120),
  logo_path text check (logo_path is null or logo_path ~ '^[0-9a-f-]{36}/[A-Za-z0-9._-]{1,100}$'),
  plan text not null default 'free' check (plan in ('free', 'cloud')),
  recording_retention_days int not null default 2 check (recording_retention_days between 1 and 2),
  created_at timestamptz not null default now(),
  left_at timestamptz,
  delete_after timestamptz
);

create table public.church_members (
  church_id uuid not null references public.churches(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner', 'staff')),
  created_at timestamptz not null default now(),
  primary key (church_id, user_id)
);
create unique index church_one_owner on public.church_members (church_id) where role = 'owner';
create index church_members_user on public.church_members (user_id);

create table public.staff_invites (
  id uuid primary key default gen_random_uuid(),
  church_id uuid not null references public.churches(id) on delete cascade,
  email text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  token_hash text not null unique,
  invited_by uuid not null references auth.users(id),
  expires_at timestamptz not null default now() + interval '7 days',
  accepted_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.computers (
  id uuid primary key default gen_random_uuid(),
  church_id uuid not null references public.churches(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  registered_by uuid references auth.users(id) on delete set null,
  seat_active boolean not null default false,
  last_seen_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);
create index computers_church on public.computers (church_id);

create table public.content_items (
  id uuid primary key default gen_random_uuid(),
  church_id uuid not null references public.churches(id) on delete cascade,
  kind text not null check (kind in ('song', 'playlist', 'service_plan', 'bible', 'layout', 'background', 'sermon_notes', 'settings')),
  title text not null default '' check (char_length(title) <= 200),
  body jsonb not null default '{}'::jsonb check (pg_column_size(body) <= 1048576),
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index content_items_church on public.content_items (church_id, kind);

create table public.stream_stats (
  id bigint generated always as identity primary key,
  church_id uuid not null references public.churches(id) on delete cascade,
  computer_id uuid references public.computers(id) on delete set null,
  idempotency_key text not null check (char_length(idempotency_key) between 8 and 80),
  recorded_at timestamptz not null default now(),
  metrics jsonb not null check (pg_column_size(metrics) <= 16384),
  unique (church_id, idempotency_key)
);

create table public.audit_events (
  id bigint generated always as identity primary key,
  church_id uuid references public.churches(id) on delete cascade,
  actor uuid,
  action text not null,
  detail jsonb not null default '{}'::jsonb,
  at timestamptz not null default now()
);
create index audit_events_church on public.audit_events (church_id, at desc);

-- Helpers (security definer, fixed search_path) ------------------------------

create or replace function app.is_member(c uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.church_members m
    join public.churches ch on ch.id = m.church_id
    where m.church_id = c and m.user_id = auth.uid() and ch.left_at is null
  );
$$;

create or replace function app.is_owner(c uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.church_members m
    where m.church_id = c and m.user_id = auth.uid() and m.role = 'owner'
  );
$$;

-- Owner actions need a session verified with the authenticator app (aal2).
create or replace function app.has_mfa() returns boolean
language sql stable set search_path = '' as $$
  select coalesce(auth.jwt() ->> 'aal', '') = 'aal2';
$$;

create or replace function app.require_owner_mfa(c uuid) returns void
language plpgsql stable security definer set search_path = '' as $$
begin
  if not app.is_owner(c) then
    raise exception 'Only the church owner can do this' using errcode = '42501';
  end if;
  if not app.has_mfa() then
    raise exception 'Confirm with your authenticator app first' using errcode = '42501';
  end if;
end;
$$;

create or replace function app.audit(c uuid, act text, d jsonb default '{}'::jsonb) returns void
language sql security definer set search_path = '' as $$
  insert into public.audit_events (church_id, actor, action, detail) values (c, auth.uid(), act, d);
$$;

grant usage on schema app to authenticated;
grant execute on function app.is_member(uuid), app.is_owner(uuid), app.has_mfa() to authenticated;

-- Limits, enforced by the database whatever the app sends --------------------

create or replace function app.enforce_staff_limit() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.role = 'staff' then
    perform pg_advisory_xact_lock(hashtextextended(new.church_id::text, 1));
    if (select count(*) from public.church_members
        where church_id = new.church_id and role = 'staff') >= 4 then
      raise exception 'A church can have up to 4 staff logins' using errcode = 'check_violation';
    end if;
  end if;
  return new;
end;
$$;
create trigger staff_limit before insert or update of role on public.church_members
  for each row execute function app.enforce_staff_limit();

create or replace function app.enforce_computer_limits() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform pg_advisory_xact_lock(hashtextextended(new.church_id::text, 2));
  if new.revoked_at is null and (tg_op = 'INSERT' or old.revoked_at is not null) then
    if (select count(*) from public.computers
        where church_id = new.church_id and revoked_at is null and id <> new.id) >= 4 then
      raise exception 'A church can register up to 4 computers' using errcode = 'check_violation';
    end if;
  end if;
  if new.revoked_at is not null then
    new.seat_active := false;
  end if;
  if new.seat_active and (tg_op = 'INSERT' or not old.seat_active) then
    if (select count(*) from public.computers
        where church_id = new.church_id and seat_active and id <> new.id) >= 2 then
      raise exception 'A church can use 2 seats at a time' using errcode = 'check_violation';
    end if;
  end if;
  return new;
end;
$$;
create trigger computer_limits before insert or update on public.computers
  for each row execute function app.enforce_computer_limits();

-- Row-level security ----------------------------------------------------------

alter table public.churches enable row level security;
alter table public.church_members enable row level security;
alter table public.staff_invites enable row level security;
alter table public.computers enable row level security;
alter table public.content_items enable row level security;
alter table public.stream_stats enable row level security;
alter table public.audit_events enable row level security;

revoke all on all tables in schema public from anon, authenticated;

grant select on public.churches to authenticated;
grant update (name, logo_path, recording_retention_days) on public.churches to authenticated;
create policy churches_read on public.churches for select to authenticated using (app.is_member(id));
create policy churches_owner_update on public.churches for update to authenticated
  using (app.is_owner(id) and app.has_mfa()) with check (app.is_owner(id) and app.has_mfa());

grant select on public.church_members to authenticated;
create policy members_read on public.church_members for select to authenticated using (app.is_member(church_id));

grant select on public.staff_invites to authenticated;
create policy invites_owner_read on public.staff_invites for select to authenticated using (app.is_owner(church_id));

grant select on public.computers to authenticated;
grant update (name, seat_active, last_seen_at) on public.computers to authenticated;
create policy computers_read on public.computers for select to authenticated using (app.is_member(church_id));
create policy computers_update on public.computers for update to authenticated
  using (app.is_member(church_id) and revoked_at is null) with check (app.is_member(church_id));

grant select, insert, update on public.content_items to authenticated;
create policy content_read on public.content_items for select to authenticated using (app.is_member(church_id));
create policy content_insert on public.content_items for insert to authenticated with check (app.is_member(church_id));
create policy content_update on public.content_items for update to authenticated
  using (app.is_member(church_id)) with check (app.is_member(church_id));

grant select, insert on public.stream_stats to authenticated;
create policy stats_read on public.stream_stats for select to authenticated using (app.is_member(church_id));
create policy stats_insert on public.stream_stats for insert to authenticated with check (
  app.is_member(church_id)
  and (computer_id is null or exists (
    select 1 from public.computers c
    where c.id = computer_id and c.church_id = stream_stats.church_id and c.revoked_at is null)));

grant select on public.audit_events to authenticated;
create policy audit_owner_read on public.audit_events for select to authenticated using (app.is_owner(church_id));

-- Actions (the only way to create churches, add staff, register computers) ----

create or replace function public.create_church(church_name text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare cid uuid;
begin
  if auth.uid() is null then raise exception 'Sign in first' using errcode = '42501'; end if;
  if exists (select 1 from public.church_members where user_id = auth.uid()) then
    raise exception 'This login already belongs to a church' using errcode = 'check_violation';
  end if;
  insert into public.churches (name) values (church_name) returning id into cid;
  insert into public.church_members (church_id, user_id, role) values (cid, auth.uid(), 'owner');
  perform app.audit(cid, 'church.created');
  return cid;
end;
$$;

-- The server makes the token, emails the link and passes only its SHA-256 hash.
create or replace function public.invite_staff(c uuid, invite_email text, invite_token_hash text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare iid uuid;
begin
  perform app.require_owner_mfa(c);
  if invite_token_hash !~ '^[0-9a-f]{64}$' then raise exception 'Bad invite token' using errcode = '22023'; end if;
  if (select count(*) from public.church_members where church_id = c and role = 'staff')
     + (select count(*) from public.staff_invites where church_id = c and accepted_at is null and expires_at > now()) >= 4 then
    raise exception 'A church can have up to 4 staff logins' using errcode = 'check_violation';
  end if;
  insert into public.staff_invites (church_id, email, token_hash, invited_by)
    values (c, lower(invite_email), invite_token_hash, auth.uid()) returning id into iid;
  perform app.audit(c, 'staff.invited', jsonb_build_object('invite', iid));
  return iid;
end;
$$;

create or replace function public.accept_invite(invite_token_hash text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare inv public.staff_invites;
begin
  if auth.uid() is null then raise exception 'Sign in first' using errcode = '42501'; end if;
  select * into inv from public.staff_invites
    where token_hash = invite_token_hash and accepted_at is null and expires_at > now()
    for update;
  if not found then raise exception 'This invite is not valid' using errcode = '42501'; end if;
  if lower(coalesce(auth.jwt() ->> 'email', '')) <> inv.email then
    raise exception 'This invite is for a different email' using errcode = '42501';
  end if;
  if exists (select 1 from public.church_members where user_id = auth.uid()) then
    raise exception 'This login already belongs to a church' using errcode = 'check_violation';
  end if;
  insert into public.church_members (church_id, user_id, role) values (inv.church_id, auth.uid(), 'staff');
  update public.staff_invites set accepted_at = now() where id = inv.id;
  perform app.audit(inv.church_id, 'staff.joined');
  return inv.church_id;
end;
$$;

create or replace function public.remove_staff(c uuid, staff_user uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform app.require_owner_mfa(c);
  delete from public.church_members where church_id = c and user_id = staff_user and role = 'staff';
  if not found then raise exception 'No such staff member' using errcode = 'no_data_found'; end if;
  perform app.audit(c, 'staff.removed', jsonb_build_object('user', staff_user));
end;
$$;

create or replace function public.register_computer(c uuid, computer_name text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare pid uuid;
begin
  if not app.is_member(c) then raise exception 'Not a member of this church' using errcode = '42501'; end if;
  insert into public.computers (church_id, name, registered_by) values (c, computer_name, auth.uid()) returning id into pid;
  perform app.audit(c, 'computer.registered', jsonb_build_object('computer', pid));
  return pid;
end;
$$;

create or replace function public.revoke_computer(computer uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare c uuid;
begin
  select church_id into c from public.computers where id = computer;
  if c is null then raise exception 'No such computer' using errcode = 'no_data_found'; end if;
  perform app.require_owner_mfa(c);
  update public.computers set revoked_at = now() where id = computer and revoked_at is null;
  perform app.audit(c, 'computer.revoked', jsonb_build_object('computer', computer));
end;
$$;

-- Leaving: the church exports first, then everything is deleted 30 days later.
create or replace function public.leave_church(c uuid) returns timestamptz
language plpgsql security definer set search_path = '' as $$
declare d timestamptz := now() + interval '30 days';
begin
  perform app.require_owner_mfa(c);
  update public.churches set left_at = now(), delete_after = d where id = c and left_at is null;
  update public.computers set revoked_at = now() where church_id = c and revoked_at is null;
  perform app.audit(c, 'church.left', jsonb_build_object('delete_after', d));
  return d;
end;
$$;

-- Run daily by the server (service role only).
create or replace function app.purge() returns void
language sql security definer set search_path = '' as $$
  delete from public.churches where delete_after is not null and delete_after < now();
  delete from public.stream_stats where recorded_at < now() - interval '90 days';
  delete from public.audit_events where at < now() - interval '400 days';
$$;

revoke all on function public.create_church(text), public.invite_staff(uuid, text, text),
  public.accept_invite(text), public.remove_staff(uuid, uuid), public.register_computer(uuid, text),
  public.revoke_computer(uuid), public.leave_church(uuid) from public, anon;
grant execute on function public.create_church(text), public.invite_staff(uuid, text, text),
  public.accept_invite(text), public.remove_staff(uuid, uuid), public.register_computer(uuid, text),
  public.revoke_computer(uuid), public.leave_church(uuid) to authenticated;
revoke all on function app.purge(), app.audit(uuid, text, jsonb), app.require_owner_mfa(uuid),
  app.enforce_staff_limit(), app.enforce_computer_limits() from public, anon, authenticated;
