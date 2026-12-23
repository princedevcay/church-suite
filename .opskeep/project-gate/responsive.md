# Church Suite: responsive behaviour

The app is desktop only; there is no phone or tablet layout of the main window (PG-003, PG-022).

## Main window
- Minimum 1280 by 720 (PG-022). Below that the window cannot be made smaller.
- 1280 to 1599 wide: sidebar 240px; Home tiles in a 2 by 2 grid; Screen shows preview and live panes with the suggestion panel collapsible.
- 1600 and wider: Home tiles in a row of 4; Screen shows all three panels open.
- The sidebar and the output bar with Black buttons never collapse (DESIGN rule 4).

## Output windows
- Full screen on their chosen display at that display's resolution; text scales to the output, not the main window (PG-033).

## Phone pages (PG-022, PG-034)
- Single column, 360px and up, buttons at least 64px high, text at least 16px.
- They work on the church Wi-Fi only and say so when the desk app cannot be reached.

## Slow or missing internet (PG-015, PG-035)
- Nothing in a running service waits on the network. Network features show their state in a status line and retry by themselves.
- Downloads of the app from the dashboard show file size and checksum (PG-023, PG-032).
