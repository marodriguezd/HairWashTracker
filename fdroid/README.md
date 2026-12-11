# F-Droid preparation

This directory and the `fastlane/` tree at the repo root prepare the
app for an F-Droid submission. The submission itself (a merge request
against the fdroiddata repository) is a separate, later step.

## Viability audit (11 Dec 2026)

- **License**: the project is GPL-3.0 (see `LICENSE` at the repo root).
- **Dependencies**: every package locked in `pubspec.lock` (~105 hosted
  packages, read from their published LICENSE files) is MIT, BSD or
  Apache-2.0. The single exception in flavour is `dbus` (MPL-2.0,
  still a free license; it only serves the Linux desktop build, not
  Android). The Flutter SDK itself is BSD-3-Clause.
- **Proprietary code / trackers**: none. No Google Play services, no
  Firebase, no ad SDKs; the app has no network access at all. The
  Android manifest declares only `POST_NOTIFICATIONS` and
  `RECEIVE_BOOT_COMPLETED`.
- **Build**: Flutter apps are buildable by F-Droid's buildserver from
  source with the `flutter` srclib; the draft recipe in this directory
  follows that pattern and pins Flutter 3.47.7, the version CI uses.
- **Known consequence, not a blocker**: F-Droid signs builds with its
  own key, so the F-Droid APK and the GitHub-release APK (signed with
  the project's keystore) cannot update each other in place despite
  sharing the application id. Users pick one channel and stay on it.

## Contents

- `fastlane/metadata/android/<locale>/` — store metadata in the app's
  six languages (title, short and full descriptions), plus the icon,
  screenshots and the 1.1.1 changelog under `en-US`.
- `com.marodriguezd.hairwashtracker.yml` — draft fdroiddata recipe.

## When submitting

1. Re-check the recipe against fdroiddata's current Flutter guidance.
2. Refresh the screenshots if the UI has moved on.
3. Open the merge request against fdroiddata with the recipe at
   `metadata/com.marodriguezd.hairwashtracker.yml`.
