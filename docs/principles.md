# Principles

Bifrost gives nine apps one look: the same neutrals, type, spacing, radius and motion, with one accent
colour and one logo per app. These five principles decide every choice in the system. When something is not
written down anywhere else, use them to decide.

The numbers quoted on this page are the values in `tokens/tokens.json` at the time of writing, each beside the
name of its token; the file is the source, and the page is updated when it changes. The WCAG ratios are what
the contrast gate enforces.

The direction is called "Stage": content first, bold hierarchy, one confident accent, and panels that float
on a quiet ground.

## 1. Content first

The chrome is quiet. The page title is the loudest thing on the screen: from medium windows up it is set in
the display style, and `BifrostPageHeader` and `BifrostScaffold` both do that for you. Navigation, toolbars
and borders stay in neutral tones so that the content is what you read first.

## 2. One accent

The accent marks the primary action, the selected item and focus. Nothing else is coloured except the four
semantic colours (success, warning, error, info), and those are used only for their meaning. The accent is
never used to mean a status.

Three accents sit close to a semantic colour (Fortuna's gold to warning, Moneta's mint to success,
Heimdall's blue to info). What keeps them apart is that a status is never colour alone: it always carries
its icon and a text label. `BifrostStatusPill` and `BifrostToast` do this for you through `BifrostTone`.

## 3. Flat, by tone

Surfaces are separated by tone and a 1 px border, not by shadow. Only things that float above the page cast
one: menus, dialogs, sheets and toasts. In dark mode those floating things also step one tone up, so
dialogs, sheets and menus use the `surface` tone where light mode uses `background`.

## 4. Same bones everywhere

All nine apps use the same neutrals, type scale, spacing steps, radii and motion. They come from one file,
`tokens/tokens.json`. An app never types one of these values by hand: it takes them from the theme, from
`BifrostColors.of(context)` and from the constants in `package:bifrost_ui/bifrost_ui.dart`
(`BifrostSpace`, `BifrostRadius`, `BifrostSizes`, `BifrostMotion`), or from the CSS variables on the web.

## 5. Accessible by construction

- Contrast: the colour pairs of the token file meet WCAG AA in both themes, and a script,
  `tools/contrast.mjs`, checks them for every accent; CI fails when one drops. It checks text and muted
  text on every neutral surface, the semantic colours on the surfaces and on their tints, the accent as
  text, as a fill under `onAccent` and as the focus ring on the ground (4.5:1 for text, 3:1 for the ring),
  field borders (3:1; a switch's off thumb is `muted` on its `container` track, held at 4.5:1 as muted
  text), and the focus overlay (3:1 against background, surface and ground, with text on
  it at 4.5:1). It does not check hover and pressed overlays, or disabled controls, which WCAG exempts.
  Muted text on a focused row is below 4.5:1: it cannot be while the overlay keeps its 3:1, and it is
  accepted.
- Targets: controls are `BifrostSizes.control` (44 px) high with a mouse and keyboard and
  `BifrostSizes.controlTouch` (48 px) on touch platforms (Android, iOS and
  the web, where touch is assumed); no target is smaller than `BifrostSizes.minTarget` (48 x 48).
- Focus: every interactive element shows when it has keyboard focus, in one of three ways.
  - Buttons of every kind (filled, tonal, elevated, outlined, text, icon), the floating action button and
    chips draw a ring in the accent, `BifrostSizes.focusRing` (2 px) wide, `BifrostSizes.focusOffset`
    (2 px) outside their edge, so it sits on the page and never on the button's own fill. A segmented
    control draws the ring around the whole control, and its focused segment also takes the overlay below;
    a focused selected segment shows the overlay without its tint, its label in the text colour, and
    keeps a non-colour mark of its choice: the check, or the filled glyph of `BifrostThemeModeControl`.
  - Text fields and selects draw their outline in the accent at `BifrostSizes.focusRing` (2 px), on the
    field's edge with no gap: Material's field decorator has no outer ring.
  - Checkboxes, radios, switches, list tiles, navigation bar and rail items, tabs, menu items and table
    rows show the focus overlay: the text colour at the `focusOverlay` opacity, which the contrast gate
    holds at 3:1 against background, surface and ground.
- Motion: transitions are `BifrostMotion.fast` (120 ms), `base` (200 ms) or `slow` (320 ms) with one easing. When the platform's reduced-motion setting is
  on, a page change returns the page untouched, with no transition at all.
- Text size: components follow the user's text scale; for example the display toolbar of `BifrostScaffold`
  grows with it instead of clipping the title.

## How an app is allowed to differ

Only in two ways: its accent colour and its logo. Everything else changes in this repository, for all nine
apps at once. The how is in [adopting.md](adopting.md).

See also: [tokens](tokens.md), [components](components.md), [layout](layout.md), [logos](logos.md).
