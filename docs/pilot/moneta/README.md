# Moneta, before and after

moneta-ui rebuilt on Bifrost after the pilot, compared with the app as it was on `develop`.

- `<screen>_<width>.webp`: one sheet per main screen and window width (360, 768 and 1440 px). The old look is on
  the left and the new one on the right, light above dark. The 1440 px captures are scaled to 60 %.
- `more/`: the secondary screens, the same way at 360 and 1440 px (settings, payment accounts, coupons, disputes,
  change history, deliveries), and three in the new look only, at half size (seller invitations, platform sellers,
  the product form as a dialog and as a full-screen form).
- `static/`: the public home page in English and Portuguese, old and new, light and dark. The old page had no dark
  mode. The 360 px sheets show the top of the page only.
- `stripe/payment-element.webp`: Stripe's real Payment Element drawn with the app's appearance, in a browser, with
  the sample key from Stripe's documentation. In the app captures a labelled box stands where Stripe's frame goes.
- `icons.png`: the icon set at its real sizes, as `logos/moneta/dist/contact-sheet.png`.

The app captures come from moneta-ui's `tool/screenshots/` harness (`SHOTS=before` and `after`), with the same
fixtures on both sides, in English. They are `flutter test` renders with the real fonts, not browser screenshots.
