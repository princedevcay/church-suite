# Church Suite: Project brief

One installable desktop app for the church media desk, with optional church management, website and app services shown as sample features.

## The problem

**Constraint:** Caleb's church media tools are separate programs, folders and scripts, so a church media desk has to install, open and learn each one on its own, and most need Caleb to set them up by hand.

**Evidence:** Hook-up Player is set up by copying a folder and .bat files to each church PC; Pulp Screen, Shape It and the ATEM phone control are separate installs or pages; church-apps PG-019 says Caleb sets up each Hook-up Player.

**Forces on the people served**

- Push: Sunday morning the volunteer juggles several windows and launchers; setup needs Caleb on site.
- Pull: One app on the media desk PC that does scripture, lyrics, stream rewind, sound and cameras.
- Anxiety: Will it run on our old PC and slow internet? Is the download safe? Who helps on a Sunday if it breaks?
- Habit: Separate tools, WhatsApp groups and the one member who knows computers.

**Already working or existing:** Pulp Screen (Electron desktop app, v0.1.0 built); Hook-up Player (working at LCA Accra, mpv scripts plus cloud recorder); Shape It (browser EQ, live on church-apps.vercel.app); ATEM phone control (in use at LCA); Church Apps showcase site (live); Church Management (live at LCA); Reference flow from a competitor demo (summary saved 23 Dec 2026)

## The bet

We believe a church media desk will adopt one app it can install and set up itself, so we are betting a few weeks that this produces churches outside LCA Accra run their Sunday from it without Caleb on site. We will watch churches that finish setup on their own and use it each week.

**Outcomes**

- A church media desk runs scripture, lyrics, stream rewind, sound and cameras from one app
- Churches set it up themselves without Caleb on site
- Churches ask for Church Management, a website or an app from the samples they saw

## Paths considered and rejected

- **Booth at Night: Dark first, built for the dim media booth.**: Looks less like the Church Apps site at first glance; the light theme is the secondary one.
- **Big Buttons: Large, plain controls for first-time volunteers.**: Fewer things on screen at once; experienced operators will find it slow.

## Intent

- **Product:** Desktop app for the church media desk
- **Primary user:** Media desk volunteers, mixed skill
- **Usage:** Weekly, live during services
- **Primary job:** Run what the church sees and hears during the service
- **Platform:** Windows and Mac desktop, phone remotes

## Product character

- Trustworthy: 95%
- Friendly: 85%
- Fast: 80%
- Expressive: 35%

## Chosen direction: Sunday Morning Desk

The Church Apps look, made into a calm desk app.

Carries the Church Apps site straight into the app, so the brand matches what churches already saw. Light by default for bright church offices, with a warm dark theme for the booth.

## Users & jobs

- **PG-011 Who uses it**: Church media desk volunteers of mixed skill, on a shared church computer, mostly once a week on Sunday, often on slow internet.

## Project

- **PG-003 One installable desktop app**: One app the church installs on the media desk computer, for Windows and Mac. It replaces the separate programs, folders and launchers.
- **PG-005 Kept out of the suite**: OnAir is not part of the suite. Quekall and Bible Adventure stay separate apps with their own installs.
- **PG-006 Optional church services**: Church Management, Church Website Design and Church App Development are optional extras, not prebuilt. Each shows sample features a church can have (for example pledges, attendance, sermons, live streaming, member app, push notifications). The church ticks what it wants and requests a quote or demo.
- **PG-008 How the suite is paid for**: Free full app, paid cloud extras
- **PG-009 Mac version**: Native Swift on Mac, Electron on Windows
- **PG-023 Safe installer**: Signed installers for Windows and Mac with published SHA-256 checksums, tested on older PCs (Windows 10, Intel Macs).
- **PG-024 Working name**: Church Suite, until Caleb picks a name.
- **PG-026 Church account on the website**: A church signs up on the website with email, church name and password, and confirms its email before it can sign in (stops bots).
- **PG-028 Church name and logo carry into the app**: The church name and logo set in the account appear in the desktop app after sign-in, on outputs and lower thirds.
- **PG-029 Computers and seats per church**: 2 seats, up to 4 computers
- **PG-031 Early-access key**: An early-access key entered at sign-up or in the dashboard gives a discount. Amount and terms are set by Caleb.
- **PG-032 Installers**: Mac: a disk image where the app is dragged to Applications. Windows: a normal installer. Both linked from the church dashboard.
- **PG-033 Outputs**: Separate outputs for audience screen, stage (pulpit) screen, lobby screen and a stream lower third, to any connected screen first. The stage screen has a custom layout, and stage messages can flash and change colour. When the screen is cleared it shows the church logo or a chosen background. DeckLink and NDI outputs follow once their licence terms are accepted (Pulp Screen DEC-003).
- **PG-034 Service tools**: Up to 8 timers, stage messages to the pulpit, live captions from a microphone, voice-follow scripture with spoken next and previous verse commands (grows from Pulp Screen's sermon listening) with an accuracy setting from 60 to 100% and a check-first mode that shows a suggestion to the operator before it goes on screen, a phone companion paired by QR code with a custom link name and sermon notes members can download, YouTube chapters made from the captions, backups, built-in help and a feedback button.
- **PG-036 Website holds sign-up and dashboard**: Sign-up, the church dashboard and downloads live on the Church Apps website, changed through its own reopened gate. Optional services stay there too (see PG-007).
- **PG-037 Built on both Pulp Screen apps**: Windows: the suite grows out of Pulp Screen's Electron app, which becomes the Screen module. Mac: it grows out of Pulp Screen's native Swift app (macos-swift/). On both, the other tools are rebuilt as modules inside the app, not launched as separate programs. Two apps kept in step on features.
- **PG-038 Modules inside the app, with cloud recording and stats**: Four modules: Screen (Pulp Screen: scripture suggestions, verses, lyrics and slides on the projector and stream), Stream rewind (Hook-up Player: rewind during the live service, plus a cloud recorder so a recording starts from the beginning of the service, and stream stats showing how the stream held up), Sound (Shape It: EQ), Cameras (ATEM switcher control, with phone buttons). The cloud recorder and stream stats are rebuilt for each church: each church's recordings and stats are kept apart from every other church's and from LCA's existing recorder and database.
- **PG-039 Song library and Bibles**: Songs carry section tags ([Verse], [Chorus] and so on), author and CCLI number fields, and can be imported. A church keeps several playlists and can insert a song or slide at a chosen place. Bibles can be imported from XML, the church picks a default translation, and the translation name is shown on screen.
- **PG-042 Staff limit**: Up to 4 staff logins per church, on top of the church account owner seat rules in PG-029.
- **PG-043 Security choices for the security design**: Church accounts, sync and recordings on Supabase in its London region; payments through Paystack; for live translation only caption text goes to the AI provider, audio stays in the church; code signing designed around the Apple Developer Program and Azure Trusted Signing (opening or paying for those accounts is Caleb's separate decision); the app keeps working 30 days offline before it must check the licence; an authenticator app is required for the church owner and optional for staff; when a church leaves it can export its data, which is deleted 30 days later; the first security approval covers development and a test setup with sample churches only. Detail lives in security-baseline.yaml.

## Risks

- (high) Speech recognition for scripture is untested on typical church PCs; old PCs may be too slow.
- (high) Stream rewind depends on a cloud recorder and the LCA site today; other churches need their own recorder and stats home.
- (med) Code signing for Windows and Mac costs money every year; unsigned installers raise safety warnings.
- (med) ATEM control is tied to ATEM software 10.2.1 on Intel Macs.
- (med) Caleb's reference transcript has not been received; it may change scope or look.
- (high) Accounts, licences and payments move the suite to a higher security tier: email verification, password storage, seat checks and staff invites all need the Elliot gate.
- (med) The reference is another company's product: use its flow only. Name, branding, wording and prices must be our own.
- (med) Live captions and translation need a speech and translation service with running costs; offline captions on old PCs may be slow.
- (high) A cloud recorder per church adds running server and storage costs, and holds recordings of services (people, worship music) that need retention limits and access control.
- (medium) Imported Bibles and song lyrics may be under copyright; each church needs its own licences (for example CCLI). The app records the CCLI number but does not grant a licence.
- (medium) The 4-staff limit and the 2-seat, 4-computer limit must be enforced by the server, not only by the app, or they are easy to bypass.

