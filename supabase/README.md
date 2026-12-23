# Database

Supabase (London region for hosted projects). Every table is scoped by `church_id` with row-level security on and nothing granted to `anon` (security-baseline.yaml CTL-AUTHZ-001). Staff, computer and seat limits live in database triggers, so a modified app cannot get round them (CTL-AUTHZ-003). Owner actions need a session confirmed with the authenticator app (`aal2`, CTL-AUTH-002).

Rules for every new migration:

- `enable row level security` on each new table and add policies through `app.is_member` or `app.is_owner`.
- `revoke all ... from anon, authenticated`, then grant only what the policies need.
- Add tests to `tests/database/` that prove a second sample church cannot see or change it.
- Sample data only: made-up churches and `example.test` emails.

Run locally (ports 55420 to 55429, so other projects' stacks can keep running):

```bash
supabase db start
supabase test db
supabase stop
```
