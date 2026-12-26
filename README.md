<div align="center">
  <img src="HairWashTracker/assets/icon.png" alt="Hair Wash Tracker logo" height="96" />
</div>

# Hair Wash Tracker

[![License: GPL-3.0-only](https://img.shields.io/badge/License-GPL--3.0--only-blue.svg)](LICENSE)

English · [Versión en español](README_ES.md) · [Deutsche Version](README_DE.md) · [Version française](README_FR.md) · [Versione italiana](README_IT.md) · [中文版](README_ZH.md)

Local-first Flutter application for tracking a hair-wash routine. Log wash
days on a calendar, review weekly and monthly statistics, and get an adaptive
prediction for the next recommended wash. No account, no cloud: data stays on
the device.

<p align="center">
  <img src="HairWashTracker/assets/readme_home_light.png" width="45%" alt="Home screen, light theme">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_home_dark.png" width="45%" alt="Home screen, dark theme">
</p>

## Download

Download the APK from the [releases page](https://github.com/marodriguezd/HairWashTracker/releases) and install it on an Android device. Building from source is covered under [Getting started](#getting-started). The current stable release is 1.4.1; the latest pre-release is 1.5.0.

## Features

- Interactive month calendar; tap a day to log or remove a wash
- Predicted wash dates derived from logged history
- Weekly, monthly, and all-time wash counters
- Current and best wash streaks, plus a bar chart of the latest intervals between washes
- Adaptive next-wash estimate (EWMA interval, trend, weekday affinity)
- Light, dark, and system themes; thirteen accent palettes led by Verdigris,
  the house palette shared with Project Mountain, plus Android dynamic color
  on supported devices
- Adaptive navigation (bottom bar on phones, side rail on large screens)
- Home-screen widget with last/next wash and a wash-today button, plus a launcher shortcut that logs today's wash
- Local persistence; versioned JSON backup export and import, shared through the system share sheet (CSV backups from 1.0.x still restore)
- Optional reminder notification on the predicted wash day
- A note and the products used, saved with each wash
- Interface in English, Spanish, German, French, Italian, and Chinese

## Backup format

Export writes `hair_wash_tracker_backup_YYYY-MM-DD.json` through the system
share sheet:

```json
{
  "format": "hair-wash-tracker",
  "version": 2,
  "exportedAt": "2026-10-21T12:32:00.000",
  "events": [
    {
      "date": "2026-10-14T12:00:00.000",
      "note": "Felt light",
      "products": ["Shampoo", "Hair mask"]
    },
    { "date": "2026-10-17T12:00:00.000" }
  ]
}
```

Version 2 adds the optional per-wash `note` and `products` fields (written
only when a wash carries them). Import reads that envelope, the version 1
envelope, and also restores the two shapes written by
1.0.0: a bare JSON array of `{"date": ...}` objects and a single-column CSV
with a `Date` header. The format is detected from the content, so a renamed
file still imports. A restore replaces the whole history; a file that yields
no dates, an envelope without the `format` marker, or a `version` newer than
the installed app is rejected instead of loading a partial history.

## Statistics

<p align="center">
  <img src="HairWashTracker/assets/readme_stats_light.png" width="45%" alt="Statistics screen, light theme">
  &nbsp;&nbsp;
  <img src="HairWashTracker/assets/readme_stats_dark.png" width="45%" alt="Statistics screen, dark theme">
</p>

## Tech stack

- Flutter / Dart, Material 3
- `provider` for state management
- `table_calendar` for the calendar view
- `shared_preferences` for local storage
- `dynamic_color` for Android dynamic theming

## Getting started

Requires Flutter 3.50.4 (Dart 3.14.4) or later.

```bash
git clone https://github.com/marodriguezd/HairWashTracker.git
cd HairWashTracker/HairWashTracker
flutter pub get
flutter run
```

The app opens on the current month's calendar.

The quality gate is one command, run from `HairWashTracker/`:

```bash
bash tool/gauntlet.sh
```

It checks formatting, runs the analyzer with infos and warnings as errors, and runs the full test suite — the same steps CI runs.

## Compatibility

- Android (minSdk 24, targetSdk 37)
- Adaptive launcher icon included

## License

Hair Wash Tracker — Copyright (C) 2026 Miguel Ángel Rodríguez Dalí (@marodriguezd)

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, version 3 of the License. This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.

GPL-3.0-only — see [LICENSE](LICENSE) for the full text.
