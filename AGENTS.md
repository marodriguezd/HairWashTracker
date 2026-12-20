# HairWashTracker — Agent Instructions

The only versioned agent contract in this repo. Temporal agent work lives in `.agents/` (git-ignored, never committed). Almost every rule below is enforced by a machine — the gauntlet, a named test, or a CI step; the few that cannot be are marked *discipline only*, honestly.

## 1. What this is

Local-first Flutter app that logs hair washes on a calendar, shows weekly/monthly statistics, and predicts the next wash with an adaptive model (EWMA + trend + weekday affinity). No account, no network, no analytics. Material 3, six UI languages, GPL-3.0. Only Android is validated end to end. Version lives only in `HairWashTracker/pubspec.yaml`.

## 2. The gauntlet

One command is the whole quality gate — run it from `HairWashTracker/` before pushing:

```bash
bash tool/gauntlet.sh
```

It runs, in order: `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze --fatal-infos --fatal-warnings`, and the full `flutter test`. CI runs exactly this on every push/PR to `main` (`.github/workflows/test.yml`). A change is done when the gauntlet is green locally and in CI; device-visible changes also need a debug APK checked on hardware (*discipline only* — no machine can see a phone).

## 3. Rules and their enforcement

| Rule | Enforced by |
|---|---|
| Prediction: civil-day intervals, outlier winsorizing, forward roll, weekday shift ≤ `min(2, floor(interval × 0.5))`, noon re-anchoring | `test/wash_predictive_model_test.dart` |
| Statistics and the streak contract (gap ≤ rounded adaptive interval + 1 grace day, raw gaps) | `test/statistics_calculator_test.dart` |
| One wash per civil day; toggle and future-day block; persistence round-trip and legacy-list migration; startup resilience | `test/home_view_model_test.dart` |
| Details live/die with their date; backup schema v2 out, v1 + bare-list + CSV in; corrupt store quarantined, never silently emptied | `test/services_test.dart` |
| Reminder: at most one, inexact, on the predicted day, only when enabled; preference persistence and migration | `test/reminder_test.dart` (delivery on a device: §5) |
| Widget and shortcut share the app's use case; composed labels and raw dates published together; prediction never recomputed natively | `test/widget_sync_test.dart` (on a device: §5) |
| Localization parity: same keys, same order, in all six languages | `test/localization_test.dart` |
| Material 3 from tokens; no dark-mode surface overrides | `test/theme_test.dart` |
| Identity `com.marodriguezd.hairwashtracker` (changed once, deliberately, in 1.1.1 — never again); `allowBackup="false"`; no hardcoded `Color(0x…)` in `lib/ui/` | `test/android_contract_test.dart` |
| No `BoxShadow` in `lib/`; `HapticFeedback` only inside `utils/haptics.dart`; no elastic/bounce curves; no single-word layout-marker comments (`// Bar`, `// Header`) | `test/guardrails_test.dart` |
| Tag must equal the pubspec version or the release refuses to build | `.github/workflows/build-release.yml` ("Verify tag matches app version") |

Still *discipline only* (no honest mechanism exists):

- Comments and docstrings: professional English, explain *why* (the marker ban above is mechanized; the language and the quality are not).
- Motion durations stay ≤ 500 ms (curves are mechanized; durations are not — too many legitimate non-motion durations exist to scan for).
- Merging, branch deletion, tags and releases happen only on the owner's explicit word; agents never create, edit or delete releases or tags unprompted.
- Stage only the intended files; never rewrite history (`reset --hard`, force-push, amend) or bypass hooks without explicit instruction.

## 4. Pinned stack — do not bump casually

Each pin carries its reason as a comment in `pubspec.yaml`; `pubspec.lock` is committed and CI builds exactly it.

- `dynamic_color` 2.x pairs with `material_ui` (since the Flutter 3.50.3 migration the app's `ColorScheme` is material_ui's, so 2.x is the compatible line; 1.9.0 targeted the old framework library).
- `table_calendar` is pinned exactly to 4.0.0-dev.1: the first line built on `material_ui`; the 3.x line still uses the deprecated Material library and breaks when mixed with it (no Material ancestor, header overflow). Revisit when 4.0.0 goes stable.
- `flutter_local_notifications` 23.x: the line that requires (and pairs with) compileSdk 37, adopted with the Android 17 move.
- `shared_preferences_android >=2.5.2 <3.0.0`: the old exact pin blocked the platform-interface line carrying the R8 consumer-rules fix.
- Toolchain: Flutter 3.50.3 / Dart 3.14.3 in CI (`FLUTTER_VERSION` in the workflows) and in pubspec (`sdk: ^3.14.3`); minSdk 24, target/compileSdk 37 (Android 17; pinned literally in `android/app/build.gradle.kts` because the Flutter tool's defaults still point at 36).

## 5. What machines cannot check

Verify on a real device before calling these done: notification delivery (including after reboot), widget placement and its day/night rendering and midnight rollover with the app closed, the widget's wash-today button with the app closed, launcher-shortcut cold start, haptics/dynamic color/predictive back/share sheet on hardware. Release signing secrets live only in GitHub Secrets; losing the keystore loses update continuity — custody is the owner's.

## 6. Project skill set

The set under `skills/` (at the repository root) is part of this project, not an external extra (provenance and pins: `skills/PROVENANCE.md`). Apply it as standing practice, continuously:

- Flutter and Dart work: `flutter-add-widget-test`, `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-fix-layout-issues`, `flutter-implement-json-serialization`, `flutter-setup-localization`, `flutter-animations`, `dart-use-pattern-matching`, `dart-run-static-analysis`.
- Material 3 Expressive UI: `material-expressive-skill`, checked against this project's own design system — where it and the house system disagree, the house system wins.
- Frosted Glass: `hairwashtracker-frosted-glass` is this app's own glass reference, authored from its implementation; it adapts Project Mountain's house line under this repo's constraints (above all: no `BoxShadow`).

Update the set by re-vendoring from upstream and bumping the revision in `skills/PROVENANCE.md`; never edit a vendored skill in place. Local adaptations belong in this file or in a project-owned skill under a different name. The set lives outside the Flutter package (`HairWashTracker/`), so the analyzer never sees it and no exclusion is needed in `analysis_options.yaml`.
