# About — Hair Wash Tracker

Local-first mobile app for tracking a hair-wash routine. Users tap
calendar days to log washes, review weekly and monthly statistics, and
receive adaptive predictions for the next recommended wash. There is no
account, no cloud and no network usage: all data lives on the device,
with an optional versioned JSON backup through the system share sheet
(legacy 1.0.x CSV still imports).

- **Status:** stable (`main` branch)
- **Version:** lives only in `HairWashTracker/pubspec.yaml` (the
  release workflow refuses a tag that does not match it)
- **License:** GNU General Public License v3.0 only ([LICENSE](LICENSE))
- **Identity:** `com.marodriguezd.hairwashtracker`
- **Languages:** six UI languages — English, Spanish, German, French,
  Italian and Simplified Chinese — with matching docs (`README*.md`)

## Features

- Interactive month calendar with wash-day marking and predicted-date
  hints; per-wash note and products, edited by long-pressing a day
- Adaptive next-wash prediction (EWMA interval + trend + weekday
  affinity), always rolled forward to today or later
- Optional wash-day reminder: one notification on the predicted wash
  day at a chosen time (off by default, inexact scheduling)
- Weekly, monthly and all-time counters; average and median intervals;
  current and best wash streaks against the adaptive rhythm; bar chart
  of the latest intervals
- Home-screen widget (last wash, next predicted wash, a wash-today
  button that works with the app closed) and a launcher shortcut that
  toggles today's wash
- Light/dark/system themes, four seed presets and Android dynamic
  color; adaptive navigation (bottom bar on phones, side rail on large
  screens)
- Versioned JSON backup (schema v2, carrying the per-wash details);
  restores v1 backups, the bare 1.0.x JSON list and the 1.0.x CSV;
  full data wipe. Android Auto Backup is disabled — data leaves the
  device only through this manual backup

## Tech stack

| Area | Technology |
| --- | --- |
| Language / SDK | Dart / Flutter (stable; CI pins the exact version) |
| UI system | Material 3 (`useMaterial3`, tonal surfaces, dynamic color) |
| State | `provider` (one `ChangeNotifier` ViewModel per feature over a shared history store) |
| Storage | `shared_preferences` (JSON event store) |
| Calendar | `table_calendar` |
| Sharing / files | `share_plus`, `file_picker` |
| Notifications / widget | `flutter_local_notifications` (+ `timezone`, `flutter_timezone`), `home_widget`, `quick_actions` |
| Android build | AGP 9.1.0, Kotlin 2.4.0, Gradle 9.3.1, Java 17, API 36 / minSdk 24 |
| Tests | `flutter_test` (unit, widget and file-contract suites in `test/`) |

Dependency pins that matter are documented, with their reasons, in
`HairWashTracker/pubspec.yaml` and in [AGENTS.md](AGENTS.md) §3;
`pubspec.lock` is committed so release builds are reproducible.

## Repository layout

```text
README*.md                 Product documentation (EN, ES, DE, FR, IT, ZH)
ABOUT.md                   This overview
AGENTS.md                  Agent working contract (rules + their enforcement)
LICENSE                    GPL-3.0-only, full text
HairWashTracker/           Flutter project (lib/, test/, android/, assets/)
.github/workflows/         test, build-debug and build-release pipelines
```

## Getting started

```bash
cd HairWashTracker
flutter pub get
flutter run                 # debug on a connected device
flutter build apk --debug   # debug APK
```

## Testing and quality gates

```bash
cd HairWashTracker
bash tool/gauntlet.sh       # format check + analyze (fatal infos/warnings) + full test suite
```

Continuous integration (`.github/workflows/`, actions pinned by SHA):

- `test.yml` — runs exactly the gauntlet on push/PR to `main`, plus a guard step that fails any PR touching `README_ES.md`
- `build-debug.yml` — debug APK on push/PR to `main`
- `build-release.yml` — on `v*` tags (and manual dispatch): verifies
  the tag matches the pubspec version, builds the signed release APK,
  checks signature and SHA-256, smoke-tests the artifact on an
  emulator (install, launch, startup persistence), and only then
  creates the GitHub Release

What CI cannot validate is listed in [AGENTS.md](AGENTS.md) §6:
physical-device behavior, real notification delivery, the widget and
shortcut on hardware, keystore custody, non-Android targets and any
store listing.

## Release process

Releases are cut by pushing a version tag; the workflow publishes
`HairWashTracker-<version>.apk` with a matching `.sha256` file once
the smoke test passes. Tags and GitHub Releases are immutable and are
never created, moved or deleted by automation without an explicit
owner request.

## Contributing

- Follow [AGENTS.md](AGENTS.md): minimal diffs, English *why*-comments,
  Material 3 tokens (no hardcoded colors, no shadow-based elevation),
  tests updated alongside behavior changes.
- Do not commit generated output (`build/`, `.dart_tool/`, `.gradle/`),
  secrets, or keystores.
