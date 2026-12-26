# Alexandria, before and after

Alexandria rebuilt on Bifrost, compared with the app as it was on `develop`.

- `<screen>_<width>.webp`: one sheet per state and window width (1024, 1280 and 1440 px, at 640, 800 and 900 px of
  height). The old look is on the left and the new one on the right, light above dark. Every capture is scaled to
  60 %. Alexandria is a desktop application whose smallest window is 1024 by 640, so there is no phone or tablet
  width.
- The states: the shell on Home, on a first run, with something playing, and playing while a library is scanned
  (`home`, `home-first-run`, `playing`, `playing-and-indexing`); a failed scan and a failed startup, and the
  startup's progress (`indexing-failed`, `core-unavailable`, `startup-progress`); a library as a list, in detail,
  as a grid and empty, with its menu open (`library-list`, `library-detailed`, `library-grid`, `library-empty`,
  `library-menu`); the left menu's context menu and its failure to load (`menu-context`, `menu-load-error`);
  search with results and without (`search`, `search-none`); bookmarks, none, and the form that adds one
  (`bookmarks`, `bookmarks-empty`, `bookmarks-form`); the list pages (`collections`, `collection-members`,
  `watchlists`, `reading-lists`, `deleted-items`, `missing-files`, `run-failures`); the viewers and the player
  (`comic`, `comic-failed`, `image`, `image-failed`, `document`, `page`, `video`, `video-resume`); the text
  editor, saved and with the question about unsaved changes (`editor`, `editor-unsaved`); and the dialogs: a
  file's details and those of a missing file (`details`, `details-missing`), `rename-file`, `music-metadata`,
  `video-metadata`, a library's name (`library-name`), `manage-libraries`, a confirmation that speaks of the file
  on disk (`confirm-on-disk`), `preferences` and `preferences-unsaved`, and the update offer, downloading and
  failed (`update`, `update-downloading`, `update-failed`).
- Five states have no "before" and show the new look alone, light above dark: a favorite library whose last scan
  could not read some files (`library-run-unreadable`), the chooser that adds items to a collection
  (`collection-chooser`), a comic with pages that could not be read (`comic-skipped`), a deleted file's details
  (`details-deleted`) and the warning before a series is marked as a movie (`video-marking`).
- `icons.png`: the icon set at its real sizes, as `logos/alexandria/dist/contact-sheet.png`.

The captures come from Alexandria's `tool/screenshots/` harness (`SHOTS=before` and `after`), with the same fake
gateways on both sides, in English. They are `flutter test` renders with the real fonts, not screenshots of a
running desktop: they show no window frame, and a video's picture is a flat surface.
