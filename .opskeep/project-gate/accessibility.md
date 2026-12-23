# Church Suite: accessibility

Baseline: WCAG 2.2 AA (PG-021), on the desktop app, the output windows where they have text, the phone pages and the website dashboard.

## Rules
- Contrast: text and controls use the token pairs validated at 4.5:1 or better in `tokens.json`, light and dark.
- Never colour alone: LIVE, recording, offline and error states each have a text label (PG-021, PG-014).
- Targets: all controls at least 44 by 44px on desktop and 64px high on phone remote buttons.
- Status text on Home tiles at least 20px so it reads from a step back (PG-021).
- Keyboard: every action reachable by keyboard in a logical order; Escape closes dialogs; a documented shortcut for Black on each output and for next and previous verse.
- Focus: a visible 3px focus ring in color.primary on every focusable element.
- Labels: every input has a visible label; icon-only buttons have accessible names.
- Errors: plain sentences that say what happened and what to do, next to the thing that failed.
- Reduced motion: all animation off under prefers-reduced-motion.
- Voice features (voice-follow, captions) always have a manual alternative (PG-034).

## Verify before release
- Keyboard-only run of a full service: sign in, first-run guide, show a verse, go to black, rewind, switch camera.
- Contrast check of light and dark themes on a real projector and in a dim room.
- Screen reader pass (VoiceOver on Mac, NVDA on Windows) of the main window and dialogs.
- Phone pages checked on a small Android phone.
