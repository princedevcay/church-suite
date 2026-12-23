# Church Suite: components

Token names refer to `tokens.json` (color.*, radius.*, font.*, space.unit, density.row_height).

## Navigation
- **Sidebar**: church logo and name at the top (PG-028), module entries with Lucide icons and text labels, Extras and Settings at the bottom. Active item uses color.primary text on color.surface. Width fixed; always visible (PG-012).
- **Output bar**: one Black button per open output plus the LIVE state, fixed at the top of the main window (PG-014). Carries the character of the app.

## Data display
- **Service tile** (Home): card on color.surface with radius.md, title in font.serif, live state line, LIVE frame in color.primary when its output is live. Variants: idle, live, offline. Carries the character.
- **Preview and Live panes** (Screen): two equal panes, the live one framed in color.primary with a LIVE label (PG-014, PG-021).
- **Timeline** (Stream rewind): bar from open time to now, live marker, played part in color.primary.
- **Meters** (Sound): level bars with text values.
- **Timer chip**: up to 8, each with name, time left and state.
- **Song row**: title, author, CCLI number, section tags as chips (PG-039).
- **Service plan list**: ordered items, drag or insert at a chosen place (PG-039, PG-041).
- **Layout editor**: text box positions and sizes on a background, limited to readable sizes (PG-040).
- **Stage message**: text with flash and colour options, shown only on the stage output (PG-033).
- **Check-first suggestion**: suggested verse held for the operator with Show and Skip, accuracy shown (PG-034).

## Forms
- **Text inputs and selects**: 44px high (density.row_height), 16px text, chevron on selects, labels above.
- **Buttons**: primary (color.primary with color.primary_contrast), secondary (outline color.border), danger for Black (color.danger). One primary button per panel.
- **Big remote buttons** (phone pages): full-width, at least 64px high.

## Feedback
- **Status line**: plain sentence with icon for connection, device and licence states (PG-015, PG-035).
- **Undo toast**: after song and slide edits (PG-014).
- **Suggestion card**: verse suggestion from voice-follow with Show and Skip.

## Overlays
- **First-run guide**: full-window steps with Back, Skip and Next (PG-017).
- **QR pairing dialog**: QR code, custom link name, pairing code as text, expiry (PG-034).
- **Staff dialog** (website): up to 4 staff, invite and remove, owner only (PG-042).
- **Request dialog** (Extras): chosen features summary and a button that opens the website form (PG-007).
