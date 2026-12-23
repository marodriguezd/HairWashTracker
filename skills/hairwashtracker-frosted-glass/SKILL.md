---
name: hairwashtracker-frosted-glass
description: HairWashTracker's own Frosted Glass treatment — the floating island navigation bar with real backdrop blur, scheme-tinted glass and a segment-filling selected block. Use for any work touching this app's bottom navigation or when adapting its glass bar elsewhere. Authored from this repository's implementation; there is no upstream. Adapted from Project Mountain's house glass line, under this repo's own constraints (notably: no shadows).
license: Project-owned (HairWashTracker)
---

# HairWashTracker Frosted Glass

This app has exactly one glass surface: the compact bottom
navigation, and its glass is **real glass** — the island samples and
blurs the content scrolling beneath it (`BackdropFilter`,
`ImageFilter.blur`). A translucent colour that merely imitates
transparency is a defect, not a fallback.

## The one component

`FrostedNavigationBar` (`lib/core/widgets/frosted_navigation_bar.dart`)
is the whole system. Its structure, outside in:

1. `SafeArea(top: false)` + `Padding(16, 0, 16, 12)` — the island
   floats: side margins 16, bottom margin 12.
2. `ClipRRect` at the island radius (28).
3. `BackdropFilter` with blur sigma 20 on both axes.
4. A tinted box: `surfaceContainer` at alpha **0.60 (dark) / 0.76
   (light)** — the alphas Project Mountain measured for its glass —
   with a **0.5 dp hairline border** in `outlineVariant` at 0.5 alpha.
5. The destinations row, 64 dp tall (Mountain's bar height).

Rules that keep it this app's glass and not a copy of Mountain's:

- **No shadow, ever.** This repository forbids `BoxShadow` in `lib/`
  (a guardrail test enforces it). Mountain's island carries a drop
  shadow; here the blur and the hairline alone separate the island
  from the content. Do not reintroduce one.
- **Colours come from the `ColorScheme`, never literals** (also
  guardrail-enforced in `lib/ui/`). Every preset and the dynamic
  scheme frost in their own colour because the tint is
  `surfaceContainer`, not a fixed swatch.
- **Reduced motion is opaque.** When
  `MediaQuery.disableAnimationsOf(context)` is true, the blur is
  dropped and the tint goes fully opaque.
- **No noise texture.** Mountain's glass adds one; this app's does
  not — a deliberate simplification, not an omission to "fix".

## The selected block

Destinations are equal segments of the island, and the selected one
is marked the way Mountain's bar marks it: not with Material's stock
oval pill indicator (its size and shape are fixed by the framework),
but with a **filled squircle block that spans the whole segment** —
4 dp of air on each side — in `primaryContainer`, with the icon and
label inside it in `onPrimaryContainer`. The block's shape is a
`RoundedSuperellipseBorder` at radius 18: clickables in this fleet
are exact squircles, and capsules are reserved for unique visual
elements. Unselected destinations show icon and label with no fill,
in `onSurfaceVariant`. Every segment keeps the same geometry, so the
block reads as the segment lighting up, not a badge on one icon.

## The shell contract

- The compact `Scaffold` sets `extendBody: true`, so page content
  scrolls under the island and the blur has something live to frost.
- Embedded pages leave **`frostedNavigationBarClearance` (88 dp)** of
  extra room at the end of their scrollable content — island height
  plus bottom margin plus air — so the last item can scroll fully
  clear of the bar. The calendar tab adds the same clearance as a
  bottom spacer. A new embedded page must do the same.
- The wide layout (≥ 600 dp) uses a stock `NavigationRail` with no
  glass; the island is a compact-layout treatment only.

## Parameters

The measured values live in `references/glass-parameters.md`. They
were taken from this app's implementation, itself adapted from
Mountain's rendered bar; when a value and Mountain's render disagree,
Mountain's render is the reference and this app's code — not this
document — is what changes first.
