# Chimera, before and after

Chimera's GUI rebuilt on Bifrost, compared with the app as it was on `develop`.

- `<state>_<width>.webp`: one sheet per state at 360 and 1440 px of window width (760 and 900 px of height). The
  old look is on the left and the new one on the right, light above dark. The 1440 px captures are scaled to
  60 %. The tablet width (768 by 1024 px) is here for home and one state of each family: `home`,
  `home-preferences`, `base64-decode-text`, `card-result`, `certificate-inspect-result`, `cron-result`,
  `dotnet-build-failure`, `dotnet-clean-confirm`, `hash-generate-result`, `json-table-wide`,
  `jwt-inspect-untrusted`, `qr-encode-preview`, `text-compare-differences` and `update-check-available`. All
  three widths for all 85 states would be over 250 sheets.
- `<state>_320x2.webp`: eight states in a 320 by 568 px window with text at twice its size, light then dark,
  each "before" beside its "after": `home`, `dotnet-build-form`, `dotnet-clean-confirm`, `password-result`,
  `qr-encode-preview`, `text-compare-differences`, `url-encode-failure` and `url-encode-result`.
- The states:
  - home, as it opens, scrolled to its preferences, in Portuguese, with a saved and an unsaved theme choice, and
    with the update check offered (`home`, `home-preferences`, `home-pt`, `home-theme-saved`,
    `home-theme-not-saved`, `home-update`);
  - the .NET tools: build as a form, running, failed and unsupported; test as a form and unsupported; clean as a
    form, its preview, its confirmation and unsupported; bump as a form, running and unsupported; the minimal
    library as a form and unsupported; the library, project, template and tag forms (`dotnet-build-*`,
    `dotnet-test-*`, `dotnet-clean-*`, `dotnet-bump-*`, `dotnet-init-min-*`, `dotnet-library-form`,
    `dotnet-project-form`, `project-template-form`, `dotnet-tag-form`);
  - encoders and decoders: Base64, URL, HTML, cipher, alphabet, text escape and unescape, GZIP, QR and JWT
    (`base64-*`, `url-*`, `html-*`, `cipher-*`, `alphabet-*`, `text-escape-result`, `text-unescape-result`,
    `gzip-*`, `qr-*`, `jwt-create-result`, `jwt-inspect-untrusted`);
  - data and text: JSON as a table, CSV, YAML and formatted, SQL and XML formatted, a date, a number base, a cron
    expression, text transformed, analysed and compared, lists compared (`json-*`, `sql-format-result`,
    `xml-format-result`, `date-result`, `number-base-result`, `cron-result`, `text-transform-result`,
    `text-analyze-result`, `text-compare-*`, `list-compare-*`);
  - generators: hash, checksum, password, UUID, lorem ipsum, synthetic cards, identity documents and people
    (`hash-generate-result`, `checksum-generate-result`, `password-*`, `uuid-result`, `lorem-*`, `card-result`,
    `identity-document-result`, `person-result`);
  - certificates, inspected (and failing) and converted (`certificate-*`); periodic typing
    (`type-periodic-form`); and the update check as a form, checking, with an update available and asking for
    confirmation (`update-check-*`).
- `dotnet-test-result_new.webp`: a finished .NET test run that failed. The state has no "before" (it joined the
  harness during the work) and shows the new look alone: light and dark at 360 px, then at 1440 px.
- `icons.png`: the icon set at its real sizes, as `logos/chimera/dist/contact-sheet.png`.

The captures come from Chimera's `apps/chimera_gui/tool/screenshots/` harness (`SHOTS=before` and `after`), with
the same fake services on both sides, in English except `home-pt`. They are `flutter test` renders with the real
fonts, not device screenshots: they show no status bar, browser or window frame, and each shows the first screen
of its page, so a long result continues below the picture.
