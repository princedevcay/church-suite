# Architecture

## Context and goals

Constraint: Caleb's church media tools are separate programs, folders and scripts, so a media desk has to install and learn each one, and most need Caleb on site. Goal: one app a church installs and sets up itself, that keeps a Sunday service running even when the internet drops.

## System context

Church computers run the desktop app (up to 4 per church, 2 seats). Phones on the church Wi-Fi talk only to the desk app. The cloud side is the Church Apps website and API on Vercel, Supabase in London (accounts, content sync, stats), Paystack (payments), a translation gateway calling one AI provider, and a separate Church Suite cloud recorder that keeps each church's recordings apart from every other church and from LCA's existing recorder and database.

## Components and ownership

All owned by Caleb. See `security-baseline.yaml` CMP-001 to CMP-013:

| ID | Component | Where |
|---|---|---|
| CMP-001 | Windows app (Electron, from Pulp Screen) | Church computer |
| CMP-002 | Mac app (Swift, from Pulp Screen macos-swift) | Church computer |
| CMP-003 | Offline speech engine (whisper, hash-checked) | Church computer |
| CMP-004 | Phone companion and remote pages | Church Wi-Fi |
| CMP-005 | Church Apps website: sign-up, dashboard, downloads | Vercel |
| CMP-006 | API: licence, seats, sync, stats, payments webhook | Vercel |
| CMP-007 | Supabase: Auth, Postgres with row-level security, Storage | London |
| CMP-008 | Paystack checkout and webhooks | Paystack |
| CMP-009 | Translation gateway (jdlcore pattern) | Vercel |
| CMP-010 | AI provider (DEC-003) | Third party |
| CMP-011 | Cloud recorder, one service and folder per church (DEC-002) | Separate server |
| CMP-012 | SMTP mail and Cloudflare Turnstile | Third party |
| CMP-013 | Public repo, CI, signing, update feed | GitHub, Apple, Azure |

## Data flows and deployment

FLW-001 to FLW-009 in the baseline. In short: sign-up with Turnstile and email confirmation; a desk computer signs in once and gets a revocable per-computer credential, then works 30 days offline; content syncs under row-level security; only caption text goes to translation; the recorder copies each church's stream into that church's folder for 2 days by default; stats upload with a per-computer token; Paystack payments are verified server-side; phones pair by code or QR on the church network only; signed installers and updates are checked against a SHA-256 manifest.

Environments: development, a test setup with sample churches (the only ones the first approval covers), and production (not yet approved). GitHub Actions has been blocked by a billing issue since 17 Dec 2026, so no CI gate or release runs until that is fixed.

## Interfaces and integrations

Supabase Auth and Postgres (row-level security on every table, service key only on the server), Paystack (hosted checkout, signed webhooks, verify call), AI provider through the gateway (no tools, capped), SMTP, Turnstile, ATEM switchers on the church network, the church's own stream for the recorder, Apple notarization and Azure Trusted Signing for releases.

## Decisions and change triggers

Settled on 23 Dec 2026 (Caleb, "All, 4, all picks"): Supabase London, Paystack, caption text only to the AI provider, Apple Developer Program and Azure Trusted Signing as the signing design, 30 days offline, authenticator required for owners and optional for staff, export then delete 30 days after a church leaves, 4 staff per church, first approval for development and sample churches only. Open: DEC-001 opening the signing accounts, DEC-002 recorder host, DEC-003 AI provider. Any change to these, or to tenant isolation, payments, recording or signing, needs a CHG record and re-approval.
