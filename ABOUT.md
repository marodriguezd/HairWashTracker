# About — Hair Wash Tracker

## Overview

Hair Wash Tracker is a local-first mobile application for tracking a hair-wash
routine. Users tap calendar days to log washes, review weekly and monthly
statistics, and receive adaptive predictions for the next recommended wash.
There is no account, no cloud, and no network usage: all data lives on the
device with an optional versioned JSON backup through the system share sheet
(legacy CSV copies still import).

- **Status:** stable (`main` branch)
- **Version:** `1.1.1+4` (single source: `HairWashTracker/pubspec.yaml`)
- **License:** GNU General Public License v3.0 only ([LICENSE](LICENSE))
- **Languages:** six UI languages — English, Spanish, German, French, Italian
  and Simplified Chinese — with matching docs (`README*.md`)

## Features

- Interactive month calendar with wash-day marking and predicted-date hints
- Weekly, monthly, and all-time counters plus average and median intervals
- Current and best wash streaks, judged against the adaptive rhythm, and a bar chart of the latest intervals
- Adaptive next-wash prediction (EWMA interval + trend + weekday affinity)
- Optional wash-day reminder: one notification on the predicted wash day at a chosen time (off by default; inexact scheduling, permission requested only when enabled)
- Light/dark/system themes with four seed presets and Android dynamic color
- Adaptive navigation: bottom bar on phones, side rail on large screens
- Optional per-wash note and products, edited by long-pressing a calendar day
- Home-screen widget (last/next wash with a wash-today button) and a launcher shortcut that toggles today's wash
- Versioned JSON backup export (schema v2, carrying the per-wash details),
  JSON v1 or legacy-CSV restore, and full data wipe from the data sheet

## Tech stack

| Area | Technology |
| --- | --- |
| Language / SDK | Dart / Flutter 3.47 (`stable`) |
| UI system | Material 3 (`useMaterial3`, tonal surfaces, dynamic color) |
| State | `provider` (`AppController`, single `ChangeNotifier`) |
| Storage | `shared_preferences` (JSON event store) |
| Calendar | `table_calendar` |
| Sharing / files | `share_plus`, `file_picker` |
| Notifications / widget | `flutter_local_notifications` (+ `timezone`, `flutter_timezone`), `home_widget`, `quick_actions` |
| Android build | AGP 9.1.0, Kotlin 2.4.0, Gradle 9.3.1, NDK (Flutter default), Java 17 |
| Tests | `flutter_test` (172 tests) |

## Repository layout

```text
README*.md                 Product documentation (EN, ES, DE, FR, IT, ZH)
ABOUT.md                   This overview
AGENTS.md                  Agent working contract
LICENSE                    GPL-3.0-only, full text
HairWashTracker/           Flutter project (lib/, test/, android/, assets/)
.github/workflows/         test, build-debug, build-release pipelines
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
flutter analyze             # must report no issues
flutter test                # 172 tests, must all pass
```

Continuous integration (`.github/workflows/`):

- `test.yml` — `flutter analyze` + `flutter test` on push/PR to `main`
- `build-debug.yml` — debug APK on push/PR to `main`
- `build-release.yml` — on `v*` tags (and manual dispatch): signed release
  APK, signature and SHA-256 checks, then an emulator smoke test that installs
  the artifact, launches it and fails if startup persistence errors appear. The
  GitHub Release is created only after that smoke test passes.

## Release process

Releases are cut by pushing a version tag; the release workflow builds and
publishes `HairWashTracker-<version>.apk` with a matching `.sha256` file.
Tags and GitHub Releases are immutable and are never created, moved, or
deleted by automation without an explicit owner request.

From the repository settings the following cannot be validated by CI: the
keystore contents (only the resulting signature), physical-device behaviour
(dynamic color, haptics, share sheet), non-Android targets, and any store
listing or rollout.

## Contributing

- Follow [AGENTS.md](AGENTS.md): minimal diffs, English `why`-comments,
  Material 3 tokens (no hardcoded colors, no shadow-based elevation),
  tests updated alongside behavior changes.
- Do not commit generated output (`build/`, `.dart_tool/`, `.gradle/`),
  secrets, or keystores.
