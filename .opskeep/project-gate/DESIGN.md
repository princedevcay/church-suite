# Church Suite: design source of truth

Read this before touching any UI. Decisions are cited by ID (see `decisions.yaml`). Approved 23 Dec 2026, direction A.

## Product

Church Suite (working name, PG-024) is one installable desktop app for the church media desk (PG-003). In one window a volunteer runs what the congregation and the stream see and hear during a service: Screen (scripture suggestions, verses, lyrics, slides; from Pulp Screen), Stream rewind (from Hook-up Player), Sound (EQ; from Shape It) and Cameras (ATEM switcher control) (PG-038). Stream rewind includes a cloud recorder and stream stats rebuilt for each church, kept apart from every other church and from LCA's recorder (PG-038). Up to 4 staff logins per church (PG-042). It is used weekly, live, by volunteers of mixed skill on a shared church computer, often on slow internet (PG-011). A church signs up on the Church Apps website, downloads the app from its dashboard and installs it on up to 4 computers with 2 seats (PG-026, PG-027, PG-029). The full app is free; cloud sync and live translation are paid (PG-008). Church Management, Church Website Design and Church App Development are optional services shown as sample features in the app and on the website (PG-006, PG-007). OnAir, Quekall and Bible Adventure are not part of it (PG-005).

Platforms: Windows grows from Pulp Screen's Electron app; Mac grows from Pulp Screen's native Swift app (`macos-swift/`). Both get the same modules and the same look (PG-009, PG-037).

## Direction: A, Sunday Morning Desk

"The Church Apps look, made into a calm desk app." It carries the Church Apps site's warm ivory, Instrument Serif headings with Manrope text, and logo style into the app, with a deeper red as the accent (PG-018). Light by default for bright church offices, with a warm dark theme for the booth (PG-019). It is deliberately not a dark broadcast console, not a store-like grid, and not a copy of the reference product: its flow is followed, never its name, branding or wording.

## Foundation

| Item | Decision |
|---|---|
| Theme | Light first, warm dark theme, switchable (PG-019) |
| Navigation | Persistent left sidebar: Home, then one entry per module, then Extras for the church (PG-012, PG-007) |
| Content width | Fluid inside the main window |
| Density | Medium, 44px rows and controls (PG-021) |
| Corner radius | 14px for cards, from `tokens.json` |
| Typography | Instrument Serif for page titles, Manrope for everything else |
| Primary interaction | Service view tiles on Home that open module panels (PG-013) |
| Mobile strategy | No phone version of the app; phone remotes and the phone companion are small web pages on the church Wi-Fi (PG-022, PG-034) |
| Animation | Gentle state changes only, off under reduced motion |
| Icons | Lucide outline |

## Rules

1. Home is the service view: one tile each for projector, stream, cameras and sound, showing live state. A tile opens its module (PG-013).
2. Anything the congregation or stream can see is marked LIVE with a label and a red frame, never colour alone (PG-014, PG-021).
3. Sending to an output needs a deliberate press (Go Live or Send). Nothing reaches the projector or stream on hover, selection or typing (PG-014).
4. A Black button for every output is always one press away and visible on every screen (PG-014).
5. Song and slide edits have undo; live actions have no confirmation dialog that could delay a volunteer mid-service (PG-014).
6. Outputs open as separate full-screen windows: audience, stage, lobby and stream lower third (PG-033, PG-022).
7. The app must keep running a service with no internet. Only stream rewind, cloud sync, translation, licence checks and updates need it, and each says so plainly when the connection drops (PG-015, PG-035).
8. The media desk stays signed in to the church. A volunteer never needs a login to run a service; staff sign in only for account and settings work (PG-030).
9. The church name and logo from the account show in the sidebar header and on outputs and lower thirds (PG-028).
10. Modules the church does not use are hidden, chosen in the first-run guide (PG-017).
11. Extras (Church Management, Website Design, App Development) show sample features with a request button. They never look like built-in modules and never pretend to be installed (PG-006, PG-007).
12. Button labels say what they do ("Show verse", "Start rewind"), never jargon (PG-020).
13. All colours, radii and fonts come from `tokens.json`. Do not invent values.

9. Song library, Bible import, editable layouts and backgrounds, keyboard shortcuts, file location and service planning are in v1 (PG-039, PG-040, PG-041). Custom layouts stay inside the Church Apps look and the readable sizes in PG-021.
10. Voice-follow scripture has an accuracy setting from 60 to 100% and a check-first mode where nothing reaches the audience until the operator confirms (PG-034).
11. Security choices (Supabase London, Paystack, caption text only to translation, signing, 30 days offline, owner MFA, data on leaving) are set in `security-baseline.yaml`, approved 23 Dec 2026 (PG-043). The interface never changes them.

## Do and don't

- Do show LIVE as text plus a red frame. Don't show it as a small red dot alone.
- Do keep the sidebar and Black buttons on screen at 1280 by 720. Don't hide them behind a menu to save space.
- Do label paid cloud features as paid with their state. Don't block free features behind an upgrade prompt (PG-008).

## Tokens

All values are in `tokens.json` (direction A, light and dark). Never restate them here.

## Change process

Do not edit these files by hand. Reopen a decision with `gate.py reopen --id PG-xxx --reason "..."`, then re-approve and re-seal.
