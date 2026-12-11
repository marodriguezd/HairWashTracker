# HairWashTracker — Agent Instructions

The only versioned agent contract in this repo. Temporal agent work
(prompts, reports, audits, scratch) lives in `.agents/` (git-ignored,
never committed). Every rule below names the machine that enforces it —
a test, the analyzer, or a CI step — or is honestly marked
*discipline only*.

## 1. What this is

Local-first Flutter app to track a hair-wash routine: tap calendar days
to log washes, review statistics, get an adaptive prediction of the next
wash. No account, no cloud, no network calls. Data lives in
`SharedPreferences` and leaves the device only through a manual,
versioned JSON backup (share sheet out, file picker in; legacy 1.0.x CSV
still imports).

## 2. Code map

- `HairWashTracker/lib/providers/app_controller.dart` — the single
  `ChangeNotifier`: events, theme, language, month navigation,
  import/export/clear, reminder/widget/shortcut resync.
- `lib/models/` — `wash_event.dart` (one event per civil day, dates
  anchored to local noon, optional `note`/`products`),
  `prediction_result.dart`, `theme_preference.dart`,
  `language_preference.dart`, `reminder_preference.dart`.
- `lib/services/` — `data_repository.dart` (JSON store over
  `SharedPreferences`), `file_operations_service.dart` (backup
  export/import), `reminder_service.dart`, `widget_sync_service.dart`,
  `shortcut_service.dart`. Platform plugins sit behind injectable
  gateways in the last three, which is what makes them testable.
- `lib/utils/` — `wash_predictive_model.dart` (EWMA prediction),
  `statistics_calculator.dart` (counts, intervals, streaks),
  `app_theme.dart` (Material 3 theme + the four seed colors),
  `haptics.dart`.
- `lib/l10n/app_localizations.dart` — the six-language string catalogue
  (`en`, `es`, `de`, `fr`, `it`, `zh`), English fallback.
- `lib/ui/` — `pages/` (home shell, stats, settings) and `widgets/`
  (calendar, wash-day editor, interval chart, data sheet, dialogs).
- `test/` — ten suites; §4 names the one that pins each rule.
- `.github/workflows/` — `test.yml` (analyze + test on push/PR to
  `main`), `build-debug.yml` (debug APK on push/PR), `build-release.yml`
  (`v*` tags: signed release build, emulator smoke, gated publish).

## 3. Stack and the pins that bite

- Flutter stable (CI pins its version in each workflow's
  `FLUTTER_VERSION`), Dart, AGP 9.1.0, Kotlin 2.4.0, Gradle wrapper
  9.3.1, Java 17; `compileSdk`/`targetSdk` 36, `minSdk` 24 (Flutter
  defaults in `android/app/build.gradle.kts`).
- The app version lives only in `HairWashTracker/pubspec.yaml`
  (`version:`). This file and `ABOUT.md` deliberately carry no version
  literal. Enforcement: `build-release.yml` step "Verify tag matches
  app version" refuses a `v*` tag that differs from the pubspec.
- `pubspec.lock` is committed; CI builds exactly it. Dependency pins
  with a reason (each is also a comment in `pubspec.yaml`):
  - `shared_preferences_android >=2.5.2 <3.0.0` — 2.5.0's JNI lookups
    broke under R8; 2.5.2 ships the consumer rules that fix it.
  - `flutter_local_notifications` capped at 22.x — 23.x compiles
    against API 37 and drags in `androidx.core` 1.19 (same demand);
    this app compiles against API 36. Needs core library desugaring,
    enabled in `app/build.gradle.kts`.
  - `dynamic_color` stays on 1.x — 2.x migrated to `material_ui`,
    type-incompatible with Flutter's `ColorScheme`.
  - `home_widget` 0.10.0 — compiles against API 35 and every Android
    dependency it drags in caps at `minCompileSdk` 35, so nothing
    breaks the API 36 build.
- Lint: `analysis_options.yaml` includes `package:flutter_lints`
  (platform directories excluded, no custom rules). `flutter analyze`
  must report no issues; `test.yml` runs it on every push/PR.

## 4. Rules and what enforces them

| Rule | Enforced by |
| --- | --- |
| Prediction: EWMA (α = 0.3, prior 3.0) over civil-day intervals + trend over the last ≤5 intervals + weekday affinity (≥30% of washes on one weekday and ≥5 events; shift ≤ half the interval, ≤2 days, never under a 2-day interval); interval clamped to 1–90 days; dates anchored to local noon; the chain rolls forward in adaptive steps until the next wash is today or later; ≤12 predicted dates within 90 days after it | `test/wash_predictive_model_test.dart` |
| Statistics: weeks run Monday–Sunday; average/median are `0.0` under 2 events; intervals count civil days (UTC date arithmetic), so DST cannot zero a one-day interval | `test/statistics_calculator_test.dart` |
| Streaks: a wash is on rhythm when its gap is ≤ the current adaptive interval rounded + 1 grace day; gaps judged raw, never winsorized; today's interval judges the whole history (one stable yardstick, on purpose) | `test/statistics_calculator_test.dart`, group `StatisticsCalculator streaks` |
| One wash per day; toggling persists immediately; future days cannot be toggled or edited | `test/app_controller_test.dart` |
| Per-wash details: blank note normalizes to `null`; details serialize only when present, so a detail-free history is byte-identical on disk to the pre-details format; corrupt detail fields cost the details, never the date; editing details never creates or removes a wash | `test/services_test.dart` (`WashEvent JSON`, `FileOperationsService Serialization` groups) |
| Backup: export is a schema **v2** envelope (`format`, `version`, `exportedAt`, `events`); import sniffs content and accepts v2, v1, the bare 1.0.x JSON list and the 1.0.x CSV; a missing `format` marker or a newer `version` is refused; an import yielding no dates fails instead of erasing history; import replaces the event list | `test/services_test.dart` |
| Corrupt store: a `wash_events` payload that no longer decodes is quarantined raw under `wash_events_quarantine` (first corrupt payload only) before the load falls back to empty | `test/services_test.dart` |
| Reminder: exactly one scheduled notification, for the next predicted wash day at the chosen time, re-derived on every event/preference change, never for a past instant; inexact scheduling (`inexactAllowWhileIdle`, no exact-alarm permission); off by default; notification permission requested only when the user enables it in Settings | `test/reminder_test.dart` (`reminderInstantFor`, `ReminderService`, `ReminderPreference` groups). Delivery on a real device is manual (§6) |
| Widget and shortcut: the snapshot (last wash, predicted next, today's state) and the wash-today toggle are one Dart use case shared by app, widget background callback and shortcut; actions arriving during the initial load are queued, not lost | `test/widget_sync_test.dart`. On-device behavior is manual (§6) |
| Languages: exactly the six codes; every language defines exactly the English key set; no blank values; parameterized templates keep exactly their `{days}`-style markers | `test/localization_test.dart` |
| Material 3 tokens: `useMaterial3`, shape and 8 dp spacing tokens, snackbar on `inverseSurface`, four distinct seed presets, dynamic-color override respected | `test/theme_test.dart` |
| Identity: `com.marodriguezd.hairwashtracker` in Gradle `namespace`/`applicationId` and in the release workflow + smoke script `APP_ID`; manifest keeps `android:allowBackup="false"` | `test/android_contract_test.dart`. Never change the identity: it was `io.github.marodriguezd.hairwashtracker` until 1.1.1, changed once deliberately by the owner (installed base minimal; those installs migrated by backup export/import). The test pins the current value — changing it means changing the test, which is the tripwire |
| No hardcoded colors in `lib/ui/` — widgets read `Theme.of(context).colorScheme`; the only `Color(0x…)` literals are the four seeds in `lib/utils/app_theme.dart` | `test/android_contract_test.dart` |
| Comments and docstrings in professional English, explaining *why*, never redundant *what*; no single-word layout markers (`// Bar`, …) | *Discipline only* |
| Haptics go through `Haptics.*`; motion ≤500 ms with `easeOut`-family curves; tonal surfaces via `TonalCard`, no shadow-based elevation in new widgets | *Discipline only* |
| `README_ES.md` is never edited | *Discipline only* |

## 5. Working rules

- Inspect before assuming; minimal diffs; no unrelated refactors or
  reformatting. (`dart format` is not enforced: the tree is not fully
  formatted and a gate would force a repo-wide reformat.)
- Definition of done: `flutter analyze` clean and `flutter test` green
  locally, CI green on the PR, and — for device-visible changes — a
  debug APK checked on hardware. Docs (`README*`, `ABOUT.md`, this
  file) updated when behavior, build or release contracts change.
- Git: stage only intended files (`build/`, `.dart_tool/`, `.gradle/`,
  keystores and `.agents/` never enter a commit); never rewrite
  history. Branches and PRs are the agent's to open; **merging, branch
  deletion, tags and releases happen only on the owner's explicit
  word** (*discipline only* — no machine can hold this one).

## 6. What machines cannot check

Manual, by design — CI covers the decisions, not the platform's
behavior:

- Notification delivery at the chosen time on a real device,
  including after a reboot.
- Home-screen widget on a device: placement, day/night rendering,
  labels advancing across midnight with the app closed, the wash-today
  button with the app closed.
- Launcher shortcut on a cold start, and haptics, dynamic color from
  the wallpaper, predictive back, share sheet and file picker on real
  hardware.
- Keystore custody: CI verifies the built APK's signature but cannot
  read the secret back; a lost keystore ends update compatibility.
- Non-Android targets (iOS/macOS/Windows/Linux/web) are untested;
  only Android is validated end to end. No store listing exists yet.
