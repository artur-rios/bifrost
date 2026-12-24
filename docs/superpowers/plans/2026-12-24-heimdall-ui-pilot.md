# heimdall-ui on Bifrost (pilot) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild heimdall-ui's look, logo and icons on Bifrost without changing a flow, a text or a Key, and end with before and after screenshots for the owner's go.

**Architecture:** heimdall-ui takes `bifrost_ui` as a git dependency. Its `theme.dart` returns Bifrost's themes with Heimdall's accent; its `AdaptiveScaffold` keeps its constructor and delegates to `BifrostScaffold`; its shared widgets keep their APIs and draw with Bifrost's colours and widgets. Icons are copied from Bifrost's rendered set. A screenshot harness outside `test/` captures the main screens before and after.

**Tech Stack:** Flutter 3.50.1, `material_ui`, Riverpod, go_router, `bifrost_ui`.

**Spec:** `docs/superpowers/specs/2026-12-24-bifrost-design.md` in the bifrost repository (sections "Pilot" and "The owner's answers"). Plan 1 (`2026-12-24-bifrost-0.1.0.md`) must be finished first: its `feature/foundation` branch is pushed and its checks pass.

Work happens in `/home/dev/repositories/heimdall-ui` on branch `feature/bifrost-redesign` from `develop`.

## Global Constraints

- Look only: no API, data, route or flow change. No user-facing text changes except: the word "More" in the phone's bottom bar, and the desktop window title `heimdall_ui` becoming `Heimdall`.
- Every widget Key and every text the tests find stays. An existing test is changed only when it asserts the old look (a colour, the old icon, a destination that now sits behind "More"); each such change is listed in the pull request.
- `applicationId`, package name, `APPLICATION_ID` and `BINARY_NAME` do not change.
- No colour literal and no token value typed in heimdall-ui: colours come from `Theme.of(context)` / `BifrostColors.of(context)`, sizes from `BifrostSpace`, `BifrostRadius`, `BifrostSizes`.
- Heimdall's own breakpoints stay (`lib/shared/layout/breakpoints.dart`: under 600 compact, up to and including 1024 medium, above expanded).
- Tests first, Given-When-Then names. Run the suite the way CI does (`ci/analyze-and-test.sh`), never two heavy runs at once.
- Git and commit rules as in plan 1. The pull request does not touch `yggdrasil.yml`.
- During the pilot the dependency is pinned to the head commit of bifrost's `feature/foundation`; it is re-pinned to the tag `0.1.0` after the owner's go.

## Review Focus

1. A System Admin (7 destinations) on a phone: every destination is still reachable, through the bar or "More", and the current one is always shown as selected. Test in Task 3.
2. A plain User (1 destination) and a role with 2 to 5: no "More", no assertion from Material's navigation widgets. Test in Task 3.
3. A window exactly 1024 wide: still the collapsed rail, as today. Test in Task 3.
4. A screen below a destination (a record opened from a list) in a compact window: the back control and the page's own actions are still in the app bar and reachable. Test in Task 3.
5. Dark mode on every main screen: no light-only surface, no unreadable text. Checked by the accessibility test (Task 2) and by looking at every "after" screenshot (Task 5).

---

### Task 1: Screenshot harness and the "before" set

**Files:**
- Create: `tool/screenshots/capture_test.dart`, `tool/screenshots/screenshot_support.dart`

**Interfaces:**
- Produces: `Future<void> capture(WidgetTester tester, String name)` writing `build/screenshots/<set>/<name>_<theme>_<width>.png`, where `<set>` is the `--dart-define=SHOTS=<set>` value (default `after`); `Future<void> loadScreenshotFonts()`.

The harness is a test file outside `test/` so `tool/test_bundles.dart` and the normal run never pick it up. It renders real pixels with real fonts and asserts nothing about the look.

- [ ] **Step 1: Write `screenshot_support.dart`.** `loadScreenshotFonts()` loads every family in `FontManifest.json` (this brings Material Icons) and Roboto from `$FLUTTER_ROOT/bin/cache/artifacts/material_fonts/Roboto-{Regular,Medium,Bold}.ttf`; when `package:bifrost_ui/testing.dart` is importable (after Task 2) it is replaced by `loadBifrostFonts()` plus the same Roboto fallback. `capture` wraps the pumped app in a `RepaintBoundary`, calls `toImage(pixelRatio: 1)` inside `tester.runAsync`, and writes the PNG.
- [ ] **Step 2: Write `capture_test.dart`.** For each theme in `{light, dark}` and each size in `{360×760, 768×1024, 1440×900}`, pump these screens through the app's real router with the fakes the existing screen tests use (`test/support/pump_app.dart` and the fixtures beside each screen's test), signed in as a System Admin:

  | Name | Screen |
  |---|---|
  | `sign-in` | The sign-in screen, signed out |
  | `home` | Home |
  | `scopes` | Scopes list with at least 8 rows |
  | `scope-detail` | One scope's record |
  | `scope-create` | The create-scope form with one field in error |
  | `confirm` | A delete confirmation open over the scopes list |
  | `profile` | Profile |
  | `audit-log` | Audit log with rows |
  | `empty` | A list with no rows (its empty state) |
  | `error` | A list whose load failed (its error state) |

- [ ] **Step 3: Run** `flutter test tool/screenshots/capture_test.dart --dart-define=SHOTS=before`. Expected: 60 PNGs in `build/screenshots/before/`, text readable (not boxes), icons drawn. Look at six of them to confirm.
- [ ] **Step 4: Keep the set.** Copy `build/screenshots/before/` to `/home/dev/repositories/.superpowers/pilot/heimdall/before/` (outside the repository; `build/` is ignored).
- [ ] **Step 5: Commit** `test: add a screenshot harness for the main screens`.

### Task 2: Depend on Bifrost and swap the theme

**Files:**
- Modify: `pubspec.yaml`, `pubspec.lock`, `lib/app/theme.dart`
- Modify: `tool/screenshots/screenshot_support.dart`
- Test: `test/app/theme_test.dart`

**Interfaces:**
- Consumes: `BifrostTheme.light/dark({required BifrostAccent accent})`, `BifrostAccents.heimdall`, `BifrostColors`.
- Produces: `ThemeData buildLightTheme()` and `ThemeData buildDarkTheme()` keep their names and signatures (the app, `test/support/pump_app.dart` and many tests call them). `heimdallSeedColor` is removed.

- [ ] **Step 1: Add the dependency:**

```yaml
  bifrost_ui:
    git:
      url: https://github.com/artur-rios/bifrost.git
      ref: <head commit of feature/foundation>
      path: packages/bifrost_ui
```

  The URL is the public GitHub mirror, as fortuna-ui fetches fortuna-api: Forgejo refuses anonymous fetches, and no CI container holds a credential for it, so no workflow needs a rewrite and `release-windows.yml` is not touched. Until the owner has the mirror (it comes with yggdrasil's catalog entry for bifrost), GitHub does not have the repository: run every `flutter`/`dart` command that resolves packages with a rewrite that lives only in that command's environment, never in a git config file: `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=url.https://git.techcraftsmen.net/artur-rios/bifrost.insteadOf GIT_CONFIG_VALUE_0=https://github.com/artur-rios/bifrost flutter pub get` (this machine's stored Forgejo credential then serves the fetch). `pubspec.lock` records the GitHub URL and the resolved commit. A `ci-check` container has neither the rewrite nor a credential: a `ci-check` that resolves packages cannot pass until the mirror exists; say so where a step asks for one, and do not claim it.
- [ ] **Step 2: Write the failing tests** in `test/app/theme_test.dart` (keep the three existing ones):

```dart
test('GivenLightTheme_WhenBuilt_ThenItsPrimaryIsHeimdallsLightAccent', () => expect(buildLightTheme().colorScheme.primary, BifrostAccents.heimdall.light));
test('GivenDarkTheme_WhenBuilt_ThenItsPrimaryIsHeimdallsDarkAccent', () => expect(buildDarkTheme().colorScheme.primary, BifrostAccents.heimdall.dark));
test('GivenEitherTheme_WhenBuilt_ThenItCarriesBifrostsColours', () { expect(buildLightTheme().extension<BifrostColors>(), isNotNull); expect(buildDarkTheme().extension<BifrostColors>(), isNotNull); });
```

- [ ] **Step 3: Run** `flutter test test/app/theme_test.dart`. Expected: the three new tests FAIL.
- [ ] **Step 4: Implement** `theme.dart` as the two one-line functions (`BifrostTheme.light`/`dark` return the same instance for the same accent, so `HeimdallApp.build` may keep calling them on every build). Replace every use of `heimdallSeedColor` and the three colour literals in `lib/` (`grep -rn "Color(0x\|Colors\.[a-z]" lib | grep -v transparent`) with theme colours, and the three `fontFamily: 'monospace'` styles (`grep -rn monospace lib`) with `BifrostTextStyles.mono`.
  The old theme made every `FilledButton` as wide as its parent (`minimumSize: Size.fromHeight(48)`); Bifrost's buttons hug their label. Do not put that override back in the theme. Where a form's primary button was the full-width submit (the sign-in, sign-up, recovery, reset, two-factor and verify-email screens, and any form whose tests or layout rely on it: `grep -rn "FilledButton" lib/features/auth`), keep it full width at the call site (`SizedBox(width: double.infinity, child: ...)`), with the same Key, text and callback. Everything else hugs.
- [ ] **Step 5: Run the whole suite** with `ci/analyze-and-test.sh` (`FLUTTER_SDK_DIR=~/sdk/flutter`). Expected: analysis clean. For each failing test decide: (a) it asserts the old look (a seed-derived colour, a Material default size): update it to the new value and note it for the pull request; (b) it found a real regression (a tap target under 48, contrast, an overflow, a widget no longer found): fix the cause in heimdall-ui, or in Bifrost on `feature/foundation` when the theme is at fault (push it, move the `ref`). `test/a11y/accessibility_test.dart` must pass untouched.
- [ ] **Step 6: Commit** `feat: take the theme from bifrost`.

### Task 3: The shell

**Files:**
- Modify: `lib/shared/layout/adaptive_scaffold.dart`, `lib/shared/layout/app_shell.dart` (only what the shell's look needs), `lib/app/heimdall_app.dart` (footer colour)
- Create: `assets/brand/mark.png`, `assets/brand/2.0x/mark.png`, `assets/brand/3.0x/mark.png` (from bifrost `logos/heimdall/dist/flutter/`); register in `pubspec.yaml`
- Test: `test/shared/layout/adaptive_scaffold_test.dart`

**Interfaces:**
- Consumes: `BifrostScaffold`, `BifrostDestination`, `BifrostWindowClass`.
- Produces: `AdaptiveScaffold` with the same constructor. It builds a `BifrostScaffold` with: destinations mapped one to one; `windowClass` from `context.breakpoint` (compact → compact, medium → medium, expanded → expanded); `appBar` the same `AppBar(leading, title, actions)` as today (null when all three are null); `brand` a row of the mark (32) and "Heimdall" in the `title` style; `floatingActionButton` passed through. `BifrostScaffold` puts the body in a `SafeArea` itself in every layout, so `AdaptiveScaffold` passes `body` as it is (its three own `SafeArea` wrappers go; a `SafeArea` further down consumes nothing twice). `BifrostScaffold` publishes the window class it was given (`BifrostWindowClassScope`), so Bifrost's page header, dialogs and collection under it follow Heimdall's breakpoints, not the raw width.

- [ ] **Step 1: Write the failing tests** (add to the existing file; keep every existing test):

```dart
testWidgets('GivenCompactWidthAndSevenDestinations_WhenRendered_ThenFourAndMoreAreInTheBar', ...); // destinationsFor(systemAdmin); NavigationDestination count 5; find.text('More')
testWidgets('GivenCompactWidthAndSevenDestinations_WhenAHiddenOneIsChosenThroughMore_ThenItsIndexIsReported', ...); // tap More, tap 'About' -> 6
testWidgets('GivenCompactWidthAndAHiddenDestinationSelected_WhenRendered_ThenMoreIsSelected', ...);
testWidgets('GivenCompactWidthAndFiveDestinations_WhenRendered_ThenThereIsNoMore', ...);
testWidgets('GivenAWindowExactly1024Wide_WhenRendered_ThenTheRailIsCollapsed', ...);
testWidgets('GivenExpandedWidth_WhenRendered_ThenTheBrandShowsTheMarkAndTheName', ...); // find.byType(Image) with AssetImage 'assets/brand/mark.png'; find.text('Heimdall') in the rail
testWidgets('GivenCompactWidthAndALeadingControl_WhenRendered_ThenBackAndActionsAreInTheAppBar', ...);
testWidgets('GivenExpandedWidthAndOneDestination_WhenRendered_ThenTheContentStillFloatsOnItsPanel', ...); // a plain User: no rail, one BifrostPanel, the ground behind it
testWidgets('GivenAnyWidthAndADeviceInset_WhenRendered_ThenTheBodyIsClearOfIt', ...); // MediaQuery padding top 40: the body starts at or below it, in compact, medium and expanded
testWidgets('GivenMediumWidthAndSevenDestinations_WhenRendered_ThenEveryRailLabelIsWhole', ...); // no label's text is cut at text scale 1 (two lines allowed)
```

- [ ] **Step 2: Run** the file. Expected: the new tests FAIL, the old ones pass.
- [ ] **Step 3: Implement.** `AppVersionFooter` (under every screen, in `heimdall_app.dart`'s builder) takes `BifrostColors.ground` from medium up and `background` in compact so the panels float over one ground.
- [ ] **Step 4: Run** `ci/analyze-and-test.sh`. Expected: PASS. A test that tapped a destination which now sits behind "More" in a compact window is changed to open "More" first, and noted for the pull request.
- [ ] **Step 5: Commit** `feat: give the shell the bifrost layout`.

### Task 4: Shared widgets

**Files:**
- Modify: `lib/shared/widgets/collection_states.dart`, `list_scaffold.dart`, `adaptive_collection.dart`, `collection_pager.dart`, `notice.dart`, `failure_banner.dart`, `confirm_dialog.dart`, `list_filters.dart`, `delete_actions.dart`
- Test: the existing tests beside each (`test/shared/widgets/*_test.dart`)

**Interfaces:**
- Consumes: `BifrostEmptyState`, `BifrostErrorState` (with its `action` slot), `BifrostStatusPill`, `BifrostTone`, `BifrostColors`, `BifrostSpace`, `BifrostRadius`, `showBifrostDialog`, `showBifrostDialogRoute`, `BifrostDialogLayout`, `BifrostDialogSize`.
- Produces: no API change. Every public class, constructor, text and Key in these files stays.

Per file:
- `collection_states.dart`: the empty widget renders through `BifrostEmptyState` and the error widget through `BifrostErrorState`, with the same texts and Keys. The error widget passes Heimdall's own retry button as `action:` (it stays visible and disabled while a retry is in flight, as today) and keeps its banner. `CollectionLoading` stays Heimdall's skeleton (its FR-UX-04 requires one, and Bifrost 0.1.0 has none): only its colours (`BifrostColors.raised` on the surface), radius and spacing come from Bifrost.
- `notice.dart`, `failure_banner.dart`: semantic colours from `BifrostColors` (text and icon in the tone's colour on `BifrostColors.tint`), radius 12, always an icon with the text.
- `adaptive_collection.dart`: structure unchanged (its `DataTable` and its cards); spacing from `BifrostSpace`; the list capped at `BifrostSizes.listMax` wide and centred.
- `list_scaffold.dart`: page padding 16 compact, 24 medium, 40 expanded; filters row and pager spaced on the 4 px scale.
- `confirm_dialog.dart`, `delete_actions.dart`: from medium up the same `AlertDialog`; in compact the confirmation is a bottom sheet, with the same title, texts, buttons, Keys and result. A plain confirmation goes through `showBifrostDialog(size: BifrostDialogSize.confirmation)`. The type-to-confirm dialog is one stateful widget whose confirm button depends on its field: it is opened with `showBifrostDialogRoute(size: BifrostDialogSize.confirmation, builder: ...)` and its `build` returns a `BifrostDialogLayout(title:, content:, actions:, size:)`, state and Keys untouched.
- Status values shown as coloured text or chips in lists (active, disabled, pending): `BifrostStatusPill` with the same label.

- [ ] **Step 1: Write the failing tests** for what changes behaviourally in layout:

```dart
testWidgets('GivenCompactWidth_WhenAConfirmationIsAsked_ThenItIsABottomSheetWithTheSameButtons', ...); // no AlertDialog; the confirm and cancel Keys/texts found; confirming returns true
testWidgets('GivenMediumWidth_WhenAConfirmationIsAsked_ThenItIsStillADialog', ...);
testWidgets('GivenAFailureBanner_WhenRenderedInBothThemes_ThenItHasAnIconAndPassesContrast', ...);
testWidgets('GivenAnExpandedWindow_WhenACollectionIsShown_ThenItIsAtMost1200Wide', ...);
```

- [ ] **Step 2: Run** `flutter test test/shared/widgets`. Expected: the new tests FAIL.
- [ ] **Step 3: Implement** file by file, running that file's tests after each.
- [ ] **Step 4: Run** `ci/analyze-and-test.sh`. Expected: PASS; changed assertions noted for the pull request.
- [ ] **Step 5: Commit** `feat: restyle the shared widgets on bifrost`.

### Task 5: Screen pass

**Files:**
- Modify: screens under `lib/features/**/presentation/` only where the "after" screenshots show a layout problem

- [ ] **Step 1: Capture** `flutter test tool/screenshots/capture_test.dart --dart-define=SHOTS=after`.
- [ ] **Step 2: Look at all 60 images** beside their "before" and beside the mockup (`docs/mockups/accents-and-logos.html`, Heimdall tab). For each screen, in both themes and all three sizes, check: the page title is the loudest thing; panels float from 768 up and are edge to edge at 360; forms are one column at most 560 wide with the primary button full width at 360; lists and tables fit (cards at 360); nothing overflows, clips or wraps badly; dark has no light-only surface; the only colours are neutrals, the accent and semantic ones used for their meaning.
- [ ] **Step 3: Fix** what fails with layout-only edits (padding, max width, alignment, a `Wrap` for actions in compact, theme text styles in place of ad-hoc sizes). No text, Key, route or behaviour changes. A problem that needs one is written down for the owner instead (a "Not done" list for the pull request). Something every app will hit is fixed in Bifrost, not here.
- [ ] **Step 4: Repeat** steps 1 to 3 until a full look finds nothing. Run `ci/analyze-and-test.sh`. Expected: PASS.
- [ ] **Step 5: Commit** `feat: fit the screens to the new layout`.

### Task 6: Icons, manifest and window titles

**Files:**
- Replace from bifrost `logos/heimdall/dist/`: `web/favicon.svg`, `web/favicon.png`, `web/icons/Icon-{192,512}.png`, `web/icons/Icon-maskable-{192,512}.png`; add `web/apple-touch-icon.png`, `web/favicon-16.png`, `web/favicon-48.png`
- Modify: `web/index.html`, `web/manifest.json`
- Replace: `android/app/src/main/res/mipmap-*/ic_launcher.png`; add `mipmap-*/ic_launcher_foreground.png`, `mipmap-*/ic_launcher_monochrome.png`, `mipmap-anydpi-v26/ic_launcher.xml`, `values/ic_launcher_background.xml`
- Replace: `windows/runner/resources/app_icon.ico`; modify `windows/runner/main.cpp` (window title)
- Create: `linux/runner/resources/app_icon.png` (the 256 one) and the hicolor set for the bundle; modify `linux/CMakeLists.txt`, `linux/runner/my_application.cc` (titles, window icon)
- Test: `test/web/web_shell_test.dart`, `test/tool/static_pages_test.dart` (the mark comparison is Task 7)

- [ ] **Step 1: Write the failing tests** in `test/web/web_shell_test.dart`:

```dart
test('GivenTheManifest_WhenRead_ThenItsColoursAreTheLogoTile', () { /* background_color and theme_color == '#0a0a0a' */ });
test('GivenTheShell_WhenRead_ThenItNamesAThemeColourForEachScheme', () { /* index.html has theme-color #ffffff for (prefers-color-scheme: light) and #121212 for dark */ });
test('GivenTheShell_WhenRead_ThenTheAppleTouchIconIsItsOwnFile', () { /* href="apple-touch-icon.png" and the file exists */ });
test('GivenTheIconFiles_WhenRead_ThenNoneIsFluttersPlaceholder', () { /* every icon file listed above exists and its bytes equal the file of the same name in ../bifrost/logos/heimdall/dist when that checkout exists; skip the comparison otherwise */ });
```

- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Copy and wire.**
  - Web: copy the files; `index.html` links `favicon.svg`, `favicon.png` (32), `apple-touch-icon.png`, and replaces the single `theme-color` meta with the two media-scoped ones; `manifest.json` `background_color` and `theme_color` `#0a0a0a`.
  - Android: copy `res/`; `AndroidManifest.xml` keeps `android:icon="@mipmap/ic_launcher"`.
  - Windows: copy the `.ico`; `main.cpp` `window.Create(L"Heimdall", ...)`.
  - Linux: both titles in `my_application.cc` become `Heimdall`; set the window icon and install the icon files the way `../orpheus/linux` does (read its `CMakeLists.txt` and `my_application.cc` and mirror them). `BINARY_NAME` and `APPLICATION_ID` unchanged.
- [ ] **Step 4: Run** `ci/analyze-and-test.sh`, then `ci-check build-web .`. Expected: PASS; `build/web/favicon.svg` is the bridge.
- [ ] **Step 5: Build Linux and Android once, in a container,** the way `ci/release-build.sh` does (read it: same image, its apt packages for Linux), in debug mode without the signing keystore, one after the other: `flutter build linux --debug`, `flutter build apk --debug`. Expected: both compile; the APK's `aapt2 dump badging` shows the adaptive icon; `build/linux/x64/debug/bundle` contains the icon. If either cannot be built without release credentials, say exactly that in the pull request and do not claim it. Windows is built only by the GitHub workflow at release: say so.
- [ ] **Step 6: Commit** `feat: replace the logo and every platform icon`.

### Task 7: Static pages

**Files:**
- Modify: `tool/src/static_pages.dart` (the palette at its `:root` rules, the inline mark near line 364)
- Test: `test/tool/static_pages_test.dart`

**Interfaces:**
- Consumes: `bifrostCss` and `bifrostAccentCss['heimdall']` from `package:bifrost_ui/static.dart` (pure Dart).

- [ ] **Step 1: Write the failing tests:**

```dart
test('GivenAStaticPage_WhenBuilt_ThenItsColoursAreBifrostsVariables', () { /* the page CSS contains bifrostCss and Heimdall's accent CSS, and no hex colour of the old palette (#38608f, #a2c9fe, #d2e4ff, #1c4875) */ });
test('GivenAStaticPage_WhenBuilt_ThenItsMarkIsTheBridgeOfTheFavicon', () { /* the existing mark test, now against the new web/favicon.svg paths */ });
test('GivenAStaticPage_WhenBuilt_ThenItFollowsTheSystemScheme', () { /* contains prefers-color-scheme: dark */ });
```

- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** The pages' own rules use `var(--bf-*)` in place of the old `--primary`/`--surface` set (map each old variable to its Bifrost role: primary → accent, on-primary → on-accent, containers → raised or the accent tint, surface → background, outline → border). Buttons are pills, cards radius 12, type sizes from the scale. `@font-face` for Geist points at the Flutter build's own copies (`assets/packages/bifrost_ui/fonts/Geist-*.ttf`, confirm the paths in `build/web`), with the system stack as fallback. The inline mark is the bridge, kept equal to `web/favicon.svg` by the existing test.
- [ ] **Step 4: Run** `flutter test test/tool/static_pages_test.dart`, then `ci-check build-web .` and open two built static pages in the Playwright container at 360 and 1280, light and dark; look at the four screenshots.
- [ ] **Step 5: Commit** `feat: put the static pages on bifrost`.

### Task 8: Changelog, evidence and the pull request

**Files:**
- Modify: `CHANGELOG.md`

- [ ] **Step 1: CHANGELOG** under `[Unreleased]`, in the repository's style: `### Changed` the new look on the Bifrost design system (light and dark, phone to desktop), "More" in the phone's bottom bar for more than five destinations, the desktop window title; `### Added` the new logo and icons on every platform, a Linux window icon.
- [ ] **Step 2: Final run.** `ci/analyze-and-test.sh`, `ci-check api-client-drift .`, `ci-check build-web .`, one at a time. Expected: all pass. Capture the final "after" set and copy it to `/home/dev/repositories/.superpowers/pilot/heimdall/after/`.
- [ ] **Step 3: Evidence.** Build one comparison image per screen and size (before left, after right; light above, dark below) with a small script run in the Playwright container, saved as JPEG (quality 85) in the bifrost repository under `docs/pilot/heimdall/<screen>_<width>.jpg` (30 files). Commit them on bifrost's `feature/foundation` (`docs: add the heimdall pilot's before and after`) and push. `tea` cannot upload attachments, so pull requests show images by raw URL at that commit (`https://git.techcraftsmen.net/artur-rios/bifrost/raw/commit/<sha>/<path>`).
- [ ] **Step 4: Push and open the pull request** into `develop`: what changes and why; the dependency (pinned to a commit of bifrost's open pull request until 0.1.0 is tagged, so do not merge yet); what was tested, by command; every existing test that was changed and why; the "Not done" list from Task 5; what the owner must do after merging (nothing until the release; every CI fetch, Jenkins's checks of this pull request included, needs the public GitHub mirror of bifrost to hold the pinned commit, and at the release the tag). Embed the comparison images of six screens (`sign-in`, `home`, `scopes`, `scope-detail`, `scope-create`, `confirm`) at the three sizes and the icon contact sheet by their raw URLs, and link the folder for the rest. End with the Claude Code line.
- [ ] **Step 5: Stop for the pilot gate.** Send the owner the comparison images and the contact sheet, list the three open pull requests of plan 1 and this one, and wait for the go. Merge nothing.
