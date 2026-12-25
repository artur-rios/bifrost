# Heimdall, before and after

The pilot's evidence: heimdall-ui rebuilt on Bifrost, compared with the app as it was on `develop`.

- `<screen>_<width>.webp`: one sheet per main screen and window width (360, 768 and 1440 px). The old look is on
  the left and the new one on the right, light above dark. The 1440 px captures are scaled to 60 %.
- `more/`: the secondary screens in the new look only (light at 1440 and 360 px; dark where it was captured),
  at half size.
- `static/`: the public pages, old and new, light and dark (`home-360` shows the top of the page only).
- `web/sign-in.webp`: the built web app's sign-in page in a browser; every other app capture is a `flutter test`
  render with the real fonts.
- `icons.png`: the icon set at its real sizes, as `logos/heimdall/dist/contact-sheet.png`.

The app captures come from heimdall-ui's `tool/screenshots/` harness (`SHOTS=before`, `after` and `extra`), with
the same fixtures on both sides.
