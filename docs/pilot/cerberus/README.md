# Cerberus, before and after

cerberus-ui rebuilt on Bifrost, compared with the app as it was on `develop`.

- `<screen>_<width>.webp`: one sheet per state and window width (360, 768 and 1440 px). The old look is on the
  left and the new one on the right, light above dark. The 1440 px captures are scaled to 60 %.
- The states: the setup placeholder (`setup`); the starting page checking a stored session and failing to
  (`starting`, `starting-failed`); sign-in empty, with its three session notices, refused, with the connection lost
  and with a session that cannot be kept (`sign-in`, `sign-in-notices`, `sign-in-refused`, `sign-in-failed`,
  `sign-in-not-kept`); the second-factor challenge and its failure (`challenge`, `challenge-failed`); the page a
  signed-in user is sent to while the vault is not available (`unavailable`); `not-found`; settings on a device and
  in a browser, where preferences last one visit (`settings`, `settings-web`); and the three questions over their
  pages: sign-out's two (`sign-out-storage`, `sign-out-loss`) and the warning before *Never* (`never-warning`).
- `icons.png`: the icon set at its real sizes, as `logos/cerberus/dist/contact-sheet.png`.

The captures come from cerberus-ui's `tool/screenshots/` harness (`SHOTS=before` and `after`), with the same
fakes on both sides, in English. They are `flutter test` renders with the real fonts, not browser or device
screenshots: the device draws no status bar or system insets in them, and the Android app refuses screenshots by
design (`FLAG_SECURE`).
