# Maestro, before and after

Maestro rebuilt on Bifrost, compared with the app as it was on `develop`.

- `<state>_<width>.webp`: one sheet per state and window size (900 by 640, 1280 by 800 and 1920 by 1080 px). The
  old look is on the left and the new one on the right, light above dark. The captures are scaled to 70, 60 and
  50 %. Maestro is a desktop application whose smallest window is 900 by 640, so there is no phone or tablet
  width.
- The states: signing in, with the appearance menu open, busy, refused, and when the appearance could not be
  saved (`auth-sign-in`, `auth-appearance-menu`, `auth-busy`, `auth-error`, `auth-appearance-failed`); creating
  and recovering an account, the recovery codes and the external sign-in's settings (`auth-create-account`,
  `auth-recover`, `auth-recover-mismatch`, `auth-recovery-codes`, `auth-external-settings`); a failed start
  (`startup-failure`); the workbench loading, with no project, with projects, on a project, on one whose folder
  is gone, with a search that finds nothing, with deleted projects, with the inspector as a drawer and with the
  status strip busy (`workbench-loading`, `workbench-no-projects`, `workbench-projects`, `workbench-project`,
  `workbench-project-unavailable`, `workbench-search-none`, `workbench-deleted`, `workbench-inspector-drawer`,
  `workbench-status-busy`); a project's menus and what its lifecycle actions answer (`workbench-tools-menu`,
  `workbench-lifecycle-menu`, `workbench-lifecycle-done`, `workbench-lifecycle-error`); the three dialogs
  (`dialog-register`, `dialog-soft-delete`, `dialog-permanent-delete`); the terminal starting, running, with
  several tabs, exited and failed (`terminal-starting`, `terminal-running`, `terminal-tabs`, `terminal-exited`,
  `terminal-failure`); starting a run, with an interrupted run to recover, and while it starts (`run-start`,
  `run-start-recovery`, `run-start-starting`); runs loading, none, running, paused, retrying, finished, with
  degraded output and with a control that failed (`runs-loading`, `runs-empty`, `runs-running`, `runs-paused`,
  `runs-retry`, `runs-finished`, `runs-output-degraded`, `runs-control-failure`); a delivery merged and one
  supervised (`delivery-merged`, `delivery-supervised`); the workflows, none, the menu that creates one, a new
  one, its steps, saved and refused (`workflows-list`, `workflows-empty`, `workflow-create-menu`, `workflow-new`,
  `workflow-steps`, `workflow-saved`, `workflow-error`); health loading, ready and degraded (`health-loading`,
  `health-ready`, `health-degraded`); history, empty, with a run's evidence and its retention settings
  (`history-empty`, `history-evidence`, `history-retention`); and an update on offer and one that failed
  (`updates-available`, `updates-error`).
- Two states have no "before" and show the new look alone, light above dark: a project registration that was
  refused (`workbench-registration-refused`) and a health check with a warning (`health-warning`).
- `icons.png`: the icon set at its real sizes, as `logos/maestro/dist/contact-sheet.png`.

The captures come from Maestro's `tool/screenshots/` harness (`SHOTS=before` and `after`), with the same fake
services on both sides. They are `flutter test` renders with the fonts each side ships (the released app's
Material default on the left, Bifrost's Geist and JetBrains Mono on the right, Meslo in the terminal on both),
not screenshots of a running desktop: they show no window frame of the system, and the terminal's text is a
fixed sample.
