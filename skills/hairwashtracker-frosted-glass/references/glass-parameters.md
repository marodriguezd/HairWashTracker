# Glass parameters — HairWashTracker island bar

All values from `lib/core/widgets/frosted_navigation_bar.dart` and its
call site in `lib/ui/pages/home_page.dart`, as merged in PR #57 and
PR #59 (December 2026). Mountain's column is the reference the values
were adapted from (its device captures of 2026-12-18 and its own
glass skill).

| Parameter | This app | Mountain (reference) |
|---|---|---|
| Island side margins | 16 dp | 16 dp (space4) |
| Island bottom margin | 12 dp | 12 dp (space3) |
| Island radius | 28 dp | 28 dp (radiusIslandExpressive) |
| Blur sigma | 20 (x/y) | 20 (blurSigmaMedium) |
| Tint colour | `surfaceContainer` (scheme) | glass tint tokens |
| Tint alpha, dark | 0.60 | 0.60 |
| Tint alpha, light | 0.76 | 0.76 |
| Hairline border | 0.5 dp, `outlineVariant` @ 0.5 | specular gradient hairline |
| Drop shadow | **none (repo guardrail)** | present |
| Noise texture | none | 0.03 opacity |
| Bar height | 64 dp | ≈ 64 dp (383×64 measured) |
| Selected marker | block filling the segment, 4 dp air | block 72×57 in a ≈383 dp bar |
| Block shape | `RoundedSuperellipseBorder`, radius 18 | squircle tokens |
| Block colours | `primaryContainer` / `onPrimaryContainer` | #295017 / #C0F0A5 (Verdigrís dark, sampled) |
| Unselected content | `onSurfaceVariant` | variant tone |
| Content clearance | 88 dp (`frostedNavigationBarClearance`) | — |
| Reduced motion | blur off, tint opaque | blur off |
