# Fortuna, before and after

fortuna-ui rebuilt on Bifrost, compared with the app as it was on `develop`.

- `<screen>_<width>.webp`: one sheet per main screen and window width (360, 768 and 1440 px). The old look is on
  the left and the new one on the right, light above dark. The 1440 px captures are scaled to 60 %.
- `more/<screen>_<width>.webp`: the secondary screens, two dialogs and the date picker, the same way at 360 and
  1440 px.
- `more/<screen>.webp` (no width in the name): screens captured in the new look only, light and dark at 360 and
  1440 px, at 60 %: the account and recurring editors, the empty accounts list, a failed audit trail, the import of
  a file and its records, the installment form, password recovery, a refused sign-in, *Plans* signed out, and the
  screens that stand in for the whole window (the subscription's end, moving data, keeping a copy). The old app was
  not captured in these states.
- `more/mid-width_840.webp` and `more/mid-width_1024.webp`: five screens with long titles in windows 840 and
  1024 px wide, at half size, new look only: a title too long for its bar is drawn smaller, not cut.
- `more/dialogs_768.webp`: an editor and a confirmation on a 768 px tablet, at half size, new look only: below
  840 px the editor is full screen and the confirmation a sheet.
- `icons.png`: the icon set at its real sizes, as `logos/fortuna/dist/contact-sheet.png`.

The captures come from fortuna-ui's `tool/screenshots/` harness (`SHOTS=before` and `after`), with the same
fixtures on both sides, in English. They are `flutter test` renders with the real fonts, not browser screenshots,
and the device draws no status bar or system insets in them.
