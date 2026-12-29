# Mosaic, before and after

Mosaic rebuilt on Bifrost, compared with the app as it was on `develop` (1.0.3).

- `<state>_<width>.webp`: one sheet per state and width (360, 768 and 1440 px). The old look is on the left and
  the new one on the right, light above dark. The 1440 px captures are scaled to 60 %.
- The states: the first question and signing in (`firstopen-question`, `signin-empty`); Today
  (`today-populated`); a note read, edited and with a diagram, and a drawing (`notes-read`, `notes-edit`,
  `notes-diagram`, `drawing-canvas`); the projects, a board, a task open, a table view and a roadmap
  (`projects-list`, `board-populated`, `task-open`, `view-table`, `view-roadmap`); the calendar's month and
  week and a new event (`calendar-month`, `calendar-week`, `event-new`); a running focus session and the focus
  history (`pomodoro-running`, `focushistory-list`); the Trash asking before it deletes
  (`trash-delete-question`); the settings, the account and the plans (`settings-device`, `account-loaded`,
  `plans-list`); and the static prices page (`static-prices`).
- `icons.png`: the icon set at its real sizes, as `logos/mosaic/dist/contact-sheet.png`.

These are 22 of the 72 states captured on both sides; the pull request in mosaic-ui names the rest.

The captures come from a harness kept outside mosaic-ui: headless Chromium on the built web app, with the same
mocked servers and the same data on both sides, a touch pointer at 360 and 768 px and a mouse at 1440 px. They are
pictures of the whole page, not of a window: on a phone the bottom bar, which stays at the window's foot, is
drawn where the first screen ends, and a full-screen dialog shows its first screen with the page behind it
below. They are not screenshots of the Tauri windows or of a device.
