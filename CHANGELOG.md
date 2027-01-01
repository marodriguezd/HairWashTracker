# Changelog

All notable changes to Hair Wash Tracker are documented here. The format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.6.0] - 2027-01-02

Pre-release for testing. The current stable release remains 1.5.0.

### Added

- Wash kind: every wash can now be marked as simple, with a hair mask,
  or with a treatment. Quick logging (calendar tap, home-screen widget,
  launcher shortcut) still records a simple wash in one tap; the kind
  is picked in the day editor, next to the note and products, and can
  be changed on any past day.
- Treated washes (mask or treatment) carry a marker in the calendar,
  and Statistics gains a "Masks & treatments" card: how many treated
  washes there are, the average gap between them, and when the last
  one was. Prediction, streaks and every existing figure are unchanged:
  a treated wash counts as a wash everywhere it did before.
- Washes recorded before this version count as simple. The kind rides
  the existing backup format, so backups from older versions import
  unchanged, and a backup written by this version opened in an older
  build keeps every wash date (the older build simply has no kind to
  show).

## [1.5.0] - 2026-12-20

Pre-release for testing. The current stable release remains 1.4.1.

### Changed

- The whole codebase was rebuilt onto the architecture the project's
  Flutter skill set prescribes: MVVM with a ViewModel per feature
  (home, statistics, settings) plus an app-shell ViewModel, a formal
  data layer (repositories and platform services), immutable freezed
  models, and the code reorganized into app / core / data / domain /
  features layers. The single AppController is gone.
- Localization moved from the hand-written in-code catalogue to the
  standard ARB + gen-l10n pipeline: the six languages now live in
  .arb files and every string resolves through the generated
  AppLocalizations class.

No visible behavior changes: prediction, statistics, backups, the
home widget, reminders and settings work exactly as in 1.4.1, guarded
by the full test suite (202 tests) at every step of the migration.

## [1.4.1] - 2026-12-19

Pre-release for testing. The current stable release remains 1.3.3.

### Fixed

- The bottom navigation's selected destination now fills its whole
  segment as a rounded block with the icon and label inside it,
  replacing the stock oval pill indicator the 1.4.0 bar shipped with.

## [1.4.0] - 2026-12-19

Pre-release for testing. The current stable release remains 1.3.3.

### Changed

- Headlines and titles now use the Syne display typeface with Project
  Mountain's weights and tracking; body text keeps the system sans.
- Settings groups rest flat on the background instead of inside filled
  cards.
- Content cards take Mountain's wider 24dp corner radius.
- The bottom navigation is now a floating frosted glass island with
  backdrop blur, a translucent tint, a hairline border and
  selected-only labels.

## [1.3.3] - 2026-12-18

Pre-release for testing. The current stable release remains 1.3.2.

### Fixed

- The home-screen widget's wash button rendered as an empty pill on
  launchers that grant two rows less height than the layout assumed:
  the column overflowed and the button, last in the column, was
  squeezed until its label had no room to paint. The layout's
  vertical metrics now fit the provider's declared minimum height,
  and a contract test holds that budget.

## [1.3.2] - 2026-12-17

Pre-release for testing. The current stable release remains 1.3.1.

### Changed

- The Verdigris palette now matches Project Mountain's app as it
  actually renders, not its palette file: Mountain's shipped dark
  scheme was sampled role by role from its real interface, and its
  secondary group is the mint the indigo seed generates while its
  tertiary is the warm orange the teal seed generates. The palette's
  secondary and tertiary seeds are crossed accordingly, the sampled
  container and surface values are pinned exactly, cards sit on the
  low container step, and selected states use the primaryContainer
  pair Mountain's own selected pill and chip render with. Other
  palettes are unchanged.

## [1.3.1] - 2026-12-16

Pre-release for testing. The current stable release remains 1.3.0.

### Fixed

- Selected states (the navigation bar's active destination pill and
  the segmented button's selected segment) rendered brown on the
  Verdigris palette: the expressive scheme variant rotates the teal
  secondary seed to orange, and stock Material 3 paints selection
  with that container. Selected states now take their container from
  the active palette's secondary seed rendered with the tonal spot
  variant, so they keep the family's hue — deep teal on Verdigris.
  The palette schemes themselves are unchanged, and dynamic
  (wallpaper) color keeps its own container.

## [1.3.0] - 2026-12-16

Pre-release for testing. The current stable release remains 1.2.2.

### Added

- Nine accent palettes ported from Project Mountain, each with light
  and dark variants: Verdigris, Mocha, Blossom, Midnight, Dawn,
  Twilight, Forest, Sunset and Arctic. Every palette now carries its
  own primary, secondary and tertiary seed colors.

### Changed

- Verdigris is the default palette, and system dynamic color is off by
  default, so a fresh install shows the house palette. A preset chosen
  earlier, or an explicit "System" choice, still applies.
- The four original presets (Warm Coral, Lavender, Sage, Ocean) remain
  available as single-hue palettes.

## [1.2.2] - 2026-12-15

Pre-release for testing. The current stable release remains 1.1.1.

### Fixed

- The "Wash today" launcher shortcut now truly records the wash on a
  cold start. The 1.2.1 attempt did not cure it: with the app
  instrumented on a real device, the platform was seen delivering the
  same launch action twice, and because the shortcut toggles the day,
  the second delivery undid the first. Repeated deliveries of one
  launch are now treated as the single tap they are.

## [1.2.1] - 2026-12-15

Pre-release for testing. The current stable release remains 1.1.1.

### Fixed

- The "Wash today" launcher shortcut now records the wash on a cold
  start: the platform's startup delivery of the shortcut action could
  race the app's startup and be lost, so the app asks for the launch
  action again once it has loaded.
- A wash logged from the home-screen widget is now reflected when the
  app returns to the foreground: event loads re-read the store instead
  of serving the app's cached copy, which the widget's writes never
  reached.

## [1.2.0] - 2026-12-15

Pre-release for testing. The current stable release remains 1.1.1.

### Changed

- Rebuilt on Flutter 3.50.3 and Dart 3.14.3; the app now targets
  Android 17 (API 37).
- Page transitions follow Material 3 Expressive, including predictive
  back on Android, and the app's cards are now the stock Material
  component.
- When you browse to another month, the calendar header names that
  month instead of repeating the current one.
- Import, export and clear-data errors now appear as readable messages
  in your language instead of raw system errors.

### Fixed

- A wash logged from the home-screen widget could be overwritten when
  the app came back to the foreground; stored events are now reloaded
  on resume.
- Backups containing future dates no longer skew the prediction;
  those dates are dropped on import.
- Changing the app language now also updates the reminder, the widget
  and the launcher shortcut.
- The exported backup file remains available to the receiving app
  after the share sheet closes.
- If notification setup fails once, it is retried instead of leaving
  reminders off for the session.
- Clearing all data now also removes the quarantined copy of a
  corrupt store.
- The launcher shortcut no longer swallows taps after a failed first
  load.

## [1.1.1] - 2026-12-10

### Changed

- New application identity, `com.marodriguezd.hairwashtracker`,
  aligned with the author's other apps (earlier builds were
  `io.github.marodriguezd.*`). Android treats the new identity as a
  different app: 1.1.1 installs alongside 1.1.0 instead of updating
  it, so moving a history across takes a backup export and import.

## [1.1.0] - 2026-12-10

### Added

- A note and the products used, saved with each wash; the backup
  format moves to schema version 2 to carry them.
- Optional reminder notification on the predicted wash day.
- Home-screen widget with last/next wash and a wash-today button,
  plus a launcher shortcut that logs today's wash.
- Current and best wash streaks, and a bar chart of the latest
  intervals between washes.

## [1.0.1] - 2026-10-21

### Added

- Versioned JSON backup export and import.

## [1.0.0] - 2026-10-19

### Added

- First public release: wash logging on a month calendar, weekly,
  monthly and all-time counters, and the adaptive next-wash
  prediction (EWMA interval, trend, weekday affinity).
