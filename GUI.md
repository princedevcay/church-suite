# GUI: interface handoff

## Experience intent

"Sunday Morning Desk": warm, plain, fast. A volunteer of mixed skill on a shared church computer runs the whole service from one window, with LIVE always clearly marked and black screen one press away. Source: `.opskeep/project-gate/DESIGN.md` (direction A).

## Capability matrix

Nothing is built. Every capability is **NOT BUILT**.

| Capability | State | Source |
|---|---|---|
| First-run guide (modules, file location, screens, stream, cameras) | NOT BUILT | PG-017, PG-041 |
| Home service view | NOT BUILT | PG-013 |
| Screen: verses, lyrics, slides, timers, stage messages, captions, voice-follow with accuracy and check-first | NOT BUILT | PG-034 |
| Song library with section tags, author and CCLI, playlists, insert at place, imports | NOT BUILT | PG-039 |
| Bible XML import, default translation, translation name on screen | NOT BUILT | PG-039 |
| Editable layouts, uploaded backgrounds, logo or background on cleared screen, custom stage layout, flashing stage messages | NOT BUILT | PG-033, PG-040 |
| Stream rewind with cloud recorder and stream stats | NOT BUILT | PG-038 |
| Sound EQ | NOT BUILT | PG-038 |
| Cameras (ATEM) and phone camera remote | NOT BUILT | PG-038 |
| Phone companion with QR, custom link name, sermon notes download | NOT BUILT | PG-034 |
| Keyboard shortcuts, service planning | NOT BUILT | PG-041 |
| Live translation (paid) | NOT BUILT | PG-008, PG-043 |
| Cloud sync (paid) | NOT BUILT | PG-008 |
| Website sign-up, church dashboard, staff (up to 4), seats, downloads, payments | NOT BUILT | PG-026, PG-027, PG-042 |
| Extras for your church (samples) | NOT BUILT | PG-006, PG-007 |

## Route and screen inventory

Desktop: First-run guide, Home, Screen, Stream rewind, Sound, Cameras, Extras, Settings, and output windows (audience, stage, lobby, stream lower third). Phone: companion and camera remote. Website (through the Church Apps site's own gate): sign up, confirm email, sign in with authenticator, church dashboard, staff, computers and seats, billing, export and delete. Details in `.opskeep/project-gate/screens.md`.

## Backend contracts consumed by the UI

Planned, not final: sign-in and computer registration (returns a per-computer credential), licence check (plan, seats, offline grace), sync (church content by church, idempotent), stats upload, translation (caption text in, text out, may return "paused"), recorder start, status and signed playback link, staff invite and remove, Paystack checkout start. Contracts are defined by the API, not by the interface.

### Example contract reference

`POST /api/translate {captionText, targetLanguage}` returns `{text}` or `{paused: true, reason}`. The UI shows the original caption when paused. Example only until approved.

## UI-relevant data models

Church (name, logo, plan), Staff (name, email, role: owner or staff), Computer (name, last seen, revoked), Song (title, sections with tags, author, CCLI), Playlist and Service plan (ordered items), Bible (translation name, default flag), Layout and Background, Timer, Stage message (text, flash, colour), Recording (start, length, expires), Stats (bitrate, drops).

## Authentication and permissions

The desk stays signed in to the church; volunteers need no login to run a service. Owner-only: staff, seats and computers, payments, export, delete, recording retention. Staff: content and services. Phone: fixed actions after operator-approved pairing. States to design: signed out, needs check-in after 30 days offline, computer revoked, plan lapsed (paid features off, service continues), MFA required (owner).

## Sample interfaces

### 1. Application shell
Left sidebar (Home and the turned-on modules, Extras, Settings), top bar with church name, connection status and one Black button per output.

### 2. Collection screen
Song library: search, tags filter, list with title, author and CCLI, Add to service at a chosen place. Empty state: "No songs yet. Import or add your first song."

### 3. Detail/form screen
Song editor: title, author, CCLI number, sections with [Verse] and [Chorus] tags, preview on the chosen layout, Save with undo.

## Design and interface tokens

From `.opskeep/project-gate/tokens.json`: light bg #faf6ef, surface #ffffff, text #1f1a14, primary #a3241c; dark bg #15110d, primary #f08a74; Manrope with Instrument Serif headings; radius 8, 14, 20; 44px rows.

## Responsive and accessibility requirements

Main window from 1280 by 720 up; outputs full screen on their own display; phone pages for small screens. WCAG 2.2 AA, 44px controls, focus always visible, keyboard shortcuts for live actions, LIVE never shown by colour alone, reduced motion respected (flashing stage messages are for the stage screen only and can be turned off).

## Analytics, audit, and privacy

No tracking analytics in the app. Stream stats are per church and kept 90 days. The owner sees the church's security history (sign-ins, staff, computers, payments, exports). Machine translation is labelled on screen.

## Hard boundaries for implementers

Interface work covers presentation and approved client-side behaviour only. Do not change backend contracts, authorization, security controls, validation rules, data classification or retention, audit behaviour, business rules, payment logic, infrastructure or approval gates. Never render church content as HTML on outputs. If an interface need crosses one of these lines, raise a change proposal with a CHG record in `security-baseline.yaml` for Caleb to approve.
