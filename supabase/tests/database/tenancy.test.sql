-- Tenant isolation, roles and limits (security-baseline.yaml CTL-AUTHZ-001,
-- CTL-AUTHZ-002, CTL-AUTHZ-003, CTL-AUTH-002, CTL-DATA-001). Sample churches only.
begin;
create extension if not exists pgtap with schema extensions;
select plan(35);

-- Made-up people. No real church or person appears in this repository.
insert into auth.users (id, email, aud, role) values
  ('00000000-0000-0000-0000-00000000000a', 'owner.a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-00000000000b', 'owner.b@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-0000000000a1', 'staff1.a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-0000000000a2', 'staff2.a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-0000000000a3', 'staff3.a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-0000000000a4', 'staff4.a@example.test', 'authenticated', 'authenticated'),
  ('00000000-0000-0000-0000-0000000000a5', 'staff5.a@example.test', 'authenticated', 'authenticated');

create function pg_temp.act_as(uid text, email text, aal text default 'aal1') returns void language sql as $$
  select set_config('role', 'authenticated', true),
         set_config('request.jwt.claims', json_build_object('sub', uid, 'email', email, 'role', 'authenticated', 'aal', aal)::text, true);
$$;
create function pg_temp.as_admin() returns void language sql as $$
  select set_config('role', 'postgres', true), set_config('request.jwt.claims', '', true);
$$;
create table pg_temp.ids (k text primary key, v uuid);
grant all on pg_temp.ids to authenticated;

-- Two sample churches
select pg_temp.act_as('00000000-0000-0000-0000-00000000000a', 'owner.a@example.test');
insert into pg_temp.ids values ('A', public.create_church('Sample Church A'));
select pg_temp.act_as('00000000-0000-0000-0000-00000000000b', 'owner.b@example.test');
insert into pg_temp.ids values ('B', public.create_church('Sample Church B'));
insert into public.content_items (church_id, kind, title) select v, 'song', 'B song' from pg_temp.ids where k = 'B';
insert into pg_temp.ids select 'PB', public.register_computer(v, 'B desk') from pg_temp.ids where k = 'B';

-- 1. Church A cannot see or touch church B
select pg_temp.act_as('00000000-0000-0000-0000-00000000000a', 'owner.a@example.test');
select is((select count(*) from public.churches)::int, 1, 'A sees only its own church');
select is((select name from public.churches), 'Sample Church A', 'and it is church A');
select is((select count(*) from public.content_items)::int, 0, 'A sees none of B''s content');
select is((select count(*) from public.computers)::int, 0, 'A sees none of B''s computers');
select is((select count(*) from public.church_members)::int, 1, 'A sees only its own members');
select throws_ok($$ insert into public.content_items (church_id, kind, title) select v, 'song', 'x' from pg_temp.ids where k = 'B' $$,
  '42501', null, 'A cannot write content into B');
update public.content_items set title = 'hacked';
select pg_temp.as_admin();
select is((select title from public.content_items where church_id = (select v from pg_temp.ids where k = 'B')), 'B song', 'A''s update did not reach B''s song');
select pg_temp.act_as('00000000-0000-0000-0000-00000000000a', 'owner.a@example.test');
select throws_ok($$ select public.register_computer((select v from pg_temp.ids where k = 'B'), 'sneaky') $$,
  '42501', null, 'A cannot register a computer in B');
select throws_ok($$ insert into public.stream_stats (church_id, idempotency_key, metrics) select v, 'key-00001', '{}' from pg_temp.ids where k = 'B' $$,
  '42501', null, 'A cannot upload stats for B');
select throws_ok($$ insert into public.stream_stats (church_id, computer_id, idempotency_key, metrics)
  select (select v from pg_temp.ids where k = 'A'), (select v from pg_temp.ids where k = 'PB'), 'key-00002', '{}' $$,
  '42501', null, 'A cannot tag its stats with B''s computer');
select is((select count(*) from public.audit_events)::int, 1, 'A sees only its own audit events');

-- 2. Anonymous visitors see nothing
select set_config('role', 'anon', true), set_config('request.jwt.claims', '', true);
select throws_ok($$ select count(*) from public.churches $$, '42501', null, 'anon cannot read churches');
select throws_ok($$ select count(*) from public.content_items $$, '42501', null, 'anon cannot read content');
select throws_ok($$ select public.create_church('x') $$, '42501', null, 'anon cannot create a church');

-- 3. Owner actions need the authenticator (aal2)
select pg_temp.act_as('00000000-0000-0000-0000-00000000000a', 'owner.a@example.test', 'aal1');
select throws_ok($$ select public.invite_staff((select v from pg_temp.ids where k = 'A'), 'staff1.a@example.test', repeat('1', 64)) $$,
  '42501', 'Confirm with your authenticator app first', 'owner without the authenticator cannot invite staff');
update public.churches set name = 'Renamed without MFA';
select is((select name from public.churches), 'Sample Church A', 'owner without the authenticator cannot rename the church');

select pg_temp.act_as('00000000-0000-0000-0000-00000000000a', 'owner.a@example.test', 'aal2');
select lives_ok($$ select public.invite_staff((select v from pg_temp.ids where k = 'A'), 'staff1.a@example.test', repeat('1', 64)) $$, 'owner with the authenticator invites staff 1');
select lives_ok($$ select public.invite_staff((select v from pg_temp.ids where k = 'A'), 'staff2.a@example.test', repeat('2', 64)) $$, 'staff 2');
select lives_ok($$ select public.invite_staff((select v from pg_temp.ids where k = 'A'), 'staff3.a@example.test', repeat('3', 64)) $$, 'staff 3');
select lives_ok($$ select public.invite_staff((select v from pg_temp.ids where k = 'A'), 'staff4.a@example.test', repeat('4', 64)) $$, 'staff 4');
select throws_ok($$ select public.invite_staff((select v from pg_temp.ids where k = 'A'), 'staff5.a@example.test', repeat('5', 64)) $$,
  '23514', null, 'a fifth staff invite is refused');

-- 4. Invites: right email only, then the 4-staff limit holds in the database
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a5', 'staff5.a@example.test');
select throws_ok($$ select public.accept_invite(repeat('1', 64)) $$, '42501', null, 'an invite cannot be used by a different email');
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1', 'staff1.a@example.test');
select lives_ok($$ select public.accept_invite(repeat('1', 64)) $$, 'staff 1 joins');
select throws_ok($$ select public.accept_invite(repeat('1', 64)) $$, '42501', null, 'an invite works once');
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a2', 'staff2.a@example.test');
select public.accept_invite(repeat('2', 64));
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a3', 'staff3.a@example.test');
select public.accept_invite(repeat('3', 64));
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a4', 'staff4.a@example.test');
select public.accept_invite(repeat('4', 64));
select pg_temp.as_admin();
select throws_ok($$ insert into public.church_members (church_id, user_id, role)
  select v, '00000000-0000-0000-0000-0000000000a5', 'staff' from pg_temp.ids where k = 'A' $$,
  '23514', 'A church can have up to 4 staff logins', 'the database refuses a fifth staff member even from a direct insert');

-- 5. Staff can work on content but cannot manage staff or computers
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1', 'staff1.a@example.test', 'aal2');
select lives_ok($$ insert into public.content_items (church_id, kind, title) select v, 'song', 'Amazing Grace' from pg_temp.ids where k = 'A' $$, 'staff adds a song');
select throws_ok($$ select public.remove_staff((select v from pg_temp.ids where k = 'A'), '00000000-0000-0000-0000-0000000000a2') $$,
  '42501', 'Only the church owner can do this', 'staff cannot remove staff');
select throws_ok($$ select public.leave_church((select v from pg_temp.ids where k = 'A')) $$, '42501', null, 'staff cannot close the church');
select is((select count(*) from public.audit_events)::int, 0, 'staff cannot read the audit log');

-- 6. Up to 4 computers, 2 seats at a time
select lives_ok($$ select public.register_computer((select v from pg_temp.ids where k = 'A'), 'Desk ' || g) from generate_series(1, 4) g $$, 'four computers register');
select throws_ok($$ select public.register_computer((select v from pg_temp.ids where k = 'A'), 'Desk 5') $$,
  '23514', 'A church can register up to 4 computers', 'a fifth computer is refused');
update public.computers set seat_active = true where name in ('Desk 1', 'Desk 2');
select throws_ok($$ update public.computers set seat_active = true where name = 'Desk 3' $$,
  '23514', 'A church can use 2 seats at a time', 'a third seat at the same time is refused');

-- 7. Leaving: computers revoked, data kept 30 days, then purged
select pg_temp.act_as('00000000-0000-0000-0000-00000000000a', 'owner.a@example.test', 'aal2');
select ok(public.leave_church((select v from pg_temp.ids where k = 'A')) > now() + interval '29 days', 'deletion is set 30 days ahead');
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1', 'staff1.a@example.test');
select is((select count(*) from public.content_items)::int, 0, 'staff of a church that left no longer see its content');
select pg_temp.as_admin();
update public.churches set delete_after = now() - interval '1 second' where id = (select v from pg_temp.ids where k = 'A');
select app.purge();
select is((select count(*) from public.content_items where church_id = (select v from pg_temp.ids where k = 'A'))::int, 0, 'after 30 days the church''s data is deleted');

select * from finish();
rollback;
