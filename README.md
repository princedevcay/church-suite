# Church Suite

## Overview

Church Suite is one installable desktop app for a church media desk: scripture and lyrics on screens (Screen), stream rewind with a per-church cloud recorder and stream stats (Stream rewind), sound EQ (Sound) and camera switcher control with phone buttons (Cameras). Windows is built in Electron from Pulp Screen; Mac is built in native Swift from Pulp Screen's macos-swift app. Church accounts, staff, downloads, paid cloud sync and live translation sit on the Church Apps website. Church Management, Church Website Design and Church App Development are optional services shown as samples, not prebuilt.

**Status: design approved, nothing built.** Caleb approved the project gate and security baseline 0.1.0 on 23 Dec 2026 for development and a test setup with sample churches only. Building starts only when Caleb says go; production needs its own approval.

## Project records

- `.opskeep/project-gate/`: the project gate (decisions, DESIGN.md, screens, components, tokens).
- `security-baseline.yaml`: the canonical security record.
- `ARCHITECTURE.md`: components, boundaries, data flows and decisions.
- `SECURITY.md`: the security baseline in plain words, and how to report a problem.
- `GUI.md`: interface handoff and capability matrix.
- `client/`: Caleb's brief and the reference flow summary (flow only; never its name, branding or wording).

## Setup and operation

Not yet available. When building starts, setup will cover the Windows app (Node 22, Electron), the Mac app (Xcode, Swift), the Church Apps website and API (Next.js on Vercel), a Supabase project in the London region (development and test projects separate from production), Paystack test keys, and the recorder server setup script. Secrets go in Vercel, Supabase and the recorder server only, never in this repository; `.env.example` will list the names.

## Repository map

- `supabase/`: database schema, row-level security, limits and tests (built).
- `.github/`: CI (secret scan, dependency gate, tests, tenant isolation, baseline gate), Dependabot, code owners.
- `tools/check_baseline.py`: the CI baseline check (partial, see its header).
- Planned: `windows/` (Electron app), `macos-swift/` (Mac app), `web/` (website and API), `recorder/` (per-church recorder setup).

This repository is **public**. It must never hold church data, recordings, LCA details, keys or `.env` files. Caleb's briefs and references stay in `client/` on his Mac, which is ignored here.

## Support and change process

Caleb owns the project. Every change goes through a pull request that Caleb reviews. A change to authentication, authorization, church data, payments, translation, recording, signing or deployment is a design change: it gets a CHG record in `security-baseline.yaml` and needs Caleb's approval again. Nothing goes live, is paid for or is sent to a church without his yes.
