# Orpheus, before and after

Orpheus rebuilt on Bifrost, compared with the app as it was on `develop`.

- `<screen>_<width>.webp`: one sheet per state and window width (360, 768 and 1440 px). The old look is on the
  left and the new one on the right, light above dark. The 1440 px captures are scaled to 60 %.
- The states: the Music area as artists, an opened record, the albums grid, an empty library, a row's menu and a
  selection of songs (`music-artists`, `music-album`, `music-albums-grid`, `music-empty`, `music-menu`,
  `music-songs-selected`); `genres`; playlists as a list, a grid and one opened (`playlists`, `playlists-grid`,
  `playlist`); the queue, full and empty (`queue`, `queue-empty`); folders, with some and with none (`folders`,
  `folders-none`); search with results, without, and a phone's search sheet (`search`, `search-none`,
  `search-sheet`); the bottom panel while a scan runs, with a skipped track's notice and with the question to
  resume (`scanning`, `skipped`, `resume`); the bar while a batch autofill runs, long and short (`shell-batch`,
  `shell-batch-short`); the player and its lyrics (`player`, `player-lyrics`); statistics, empty statistics and
  the listening story, now and later in the year (`statistics`, `statistics-empty`, `story`, `story-later`);
  autofill for one song and for many (`autofill`, `batch-autofill`); and the dialogs: a question (`confirm`),
  `preferences`, `about-exports`, `restore`, the tag editor for one song and for several (`edit-tags`,
  `edit-many-tags`), a new playlist's name (`playlist-name`), `add-to-playlist`, and the update offer with its
  command (`update`, `update-command`).
- `icons.png`: the icon set at its real sizes, as `logos/orpheus/dist/contact-sheet.png`, with the notification
  icon on a light and a dark strip.

The captures come from Orpheus' `tool/screenshots/` harness (`SHOTS=before` and `after`), with the same fixture
library on both sides, in English. They are `flutter test` renders with the real fonts, not device screenshots:
they show no status bar, window frame or system insets, and the sound bars read the clock, so their shape
differs between two captures of the same state.
