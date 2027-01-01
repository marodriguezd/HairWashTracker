import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:provider/provider.dart';

import 'package:hair_wash_tracker/app/app_view_model.dart';
import 'package:hair_wash_tracker/core/theme/app_theme.dart';
import 'package:hair_wash_tracker/data/repositories/preferences_repository.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:hair_wash_tracker/data/services/file_operations_service.dart';
import 'package:hair_wash_tracker/data/wash_history.dart';
import 'package:hair_wash_tracker/domain/models/theme_preference.dart';
import 'package:hair_wash_tracker/domain/models/wash_event.dart';
import 'package:hair_wash_tracker/core/widgets/confirmation_dialog.dart';
import 'package:hair_wash_tracker/features/home/home_page.dart';
import 'package:hair_wash_tracker/features/home/home_view_model.dart';
import 'package:hair_wash_tracker/features/home/wash_day_editor_sheet.dart';
import 'package:hair_wash_tracker/features/settings/about_page.dart';
import 'package:hair_wash_tracker/features/settings/data_management_sheet.dart';
import 'package:hair_wash_tracker/features/settings/settings_page.dart';
import 'package:hair_wash_tracker/features/settings/settings_view_model.dart';
import 'package:hair_wash_tracker/features/stats/stats_page.dart';
import 'package:hair_wash_tracker/features/stats/stats_view_model.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';

/// The Widget Previewer catalogue: every screen of the app — the
/// shell and its three tabs in their meaningful states, both bottom
/// sheets and the confirmation dialog — as real, runnable renders
/// for design work (fleet standard, 21 Dec 2026: prototypes are
/// renders of the actual code, never mock images; Miguel's target
/// for the pass is 100 % screen coverage, so he can review every
/// screen without building the app).
///
/// Run it with `flutter widget-preview start` from the package root.
/// Nothing in the app imports this file, so it is tree-shaken out of
/// release builds; it exists for the previewer and for the render
/// tests in test/previews_test.dart, which keep every preview
/// compiling and rendering. The screens run on the in-memory fakes
/// below — no storage, notifications or platform services — seeded
/// with a believable wash pattern, so what is approved here is
/// literally what the app builds.
///
/// The tooling is the SDK's built-in Widget Previewer (`@Preview`
/// from package:flutter/widget_previews.dart): no third-party
/// dependency was adopted for this, so there is nothing extra to
/// licence or audit. Widgetbook was considered and set aside — a
/// separate catalogue app is more machinery than three screens
/// justify.

/// A wash pattern for the previews: a wash every three days over the
/// last three months, the most recent one yesterday, with notes,
/// products and kinds on a few entries so every surface has something
/// to show — the most recent wash is a mask wash, so the day editor
/// opens on a treated kind and the calendar shows its marker.
List<WashEvent> _sampleEvents() {
  final today = DateTime.now();
  return [
    for (var i = 0; i < 28; i++)
      WashEvent.create(
        date: today.subtract(Duration(days: 1 + i * 3)),
        note: i == 0
            ? 'Pelo muy suave hoy'
            : i == 5
            ? 'Después de entrenar'
            : null,
        products: switch (i) {
          0 => const ['Champú sólido', 'Mascarilla'],
          3 => const ['Champú sólido'],
          _ => const <String>[],
        },
        kind: switch (i) {
          0 => WashKind.mask,
          3 => WashKind.treatment,
          _ => WashKind.simple,
        },
      ),
  ];
}

/// A [WashRepository] that serves a fixed in-memory history and
/// swallows writes: previews never touch the device's storage.
class _PreviewWashRepository extends WashRepository {
  _PreviewWashRepository(this._events);

  final List<WashEvent> _events;

  @override
  Future<List<WashEvent>> loadWashEvents() async => List<WashEvent>.of(_events);

  @override
  Future<void> saveWashEvents(List<WashEvent> events) async {}

  @override
  Future<void> clearWashEvents() async {}
}

/// A [PreferencesRepository] pinned to the house defaults: Verdigris
/// preset, dynamic color off, Spanish, reminders off at 09:00 (one
/// catalogue variant turns them on to show the settings state that
/// only exists then).
class _PreviewPreferencesRepository extends PreferencesRepository {
  _PreviewPreferencesRepository({this.remindersEnabled = false});

  final bool remindersEnabled;

  @override
  Future<AppThemeMode> getThemeMode() async => AppThemeMode.system;

  @override
  Future<AppPresetTheme> getThemePreset() async => AppPresetTheme.verdigris;

  @override
  Future<bool> getUseDynamicColor() async => false;

  @override
  Future<String> getLanguageCode() async => 'es';

  @override
  Future<bool> getReminderEnabled() async => remindersEnabled;

  @override
  Future<int> getReminderTimeMinutes() async => 540;
}

/// File operations that go nowhere: the settings screen renders its
/// data-management entries but a preview never exports or imports.
class _PreviewFileOperations implements IFileOperations {
  @override
  Future<String> exportToJson(List<WashEvent> events) async => '';

  @override
  Future<List<WashEvent>> importFromBackup(String filePath) async =>
      const <WashEvent>[];

  @override
  Future<void> shareFile(String content, String filename) async {}
}

/// Frames a bottom sheet's content the way the modal presents it —
/// surface-container panel, dialog radius on the top corners,
/// anchored to the bottom of the screen — so the catalogue shows
/// the sheet as it actually appears over the app.
Widget _sheetFrame(Widget sheet) {
  return Builder(
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: scheme.surfaceContainer,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.radiusDialog),
            ),
            child: sheet,
          ),
        ),
      );
    },
  );
}

/// The preview harness: the same provider composition as main.dart,
/// with the platform services replaced by the fakes above and the
/// theme brightness pinned by the preview itself. The embedded tabs
/// are framed in a Scaffold, mirroring the shell that hosts them in
/// the app — they rely on its Material ancestor (the settings
/// language dropdown requires one), which the first render tests
/// caught missing here.
Widget _previewApp({
  required Widget child,
  required List<WashEvent> events,
  required Brightness brightness,
  bool remindersEnabled = false,
}) {
  final preferences = _PreviewPreferencesRepository(
    remindersEnabled: remindersEnabled,
  );
  final appViewModel = AppViewModel(preferencesRepository: preferences);
  final history = WashHistory();
  final repository = _PreviewWashRepository(events);
  final homeViewModel = HomeViewModel(
    repository: repository,
    preferencesRepository: preferences,
    appViewModel: appViewModel,
    history: history,
  );
  final settingsViewModel = SettingsViewModel(
    repository: repository,
    fileOperations: _PreviewFileOperations(),
    appViewModel: appViewModel,
    preferencesRepository: preferences,
    onHistoryChanged: homeViewModel.refreshEventsFromStorage,
    onReminderSettingsChanged: homeViewModel.resyncReminder,
  );
  final statsViewModel = StatsViewModel(
    history: history,
    appViewModel: appViewModel,
  );
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AppViewModel>.value(value: appViewModel),
      ChangeNotifierProvider<WashHistory>.value(value: history),
      ChangeNotifierProvider<HomeViewModel>.value(value: homeViewModel),
      ChangeNotifierProvider<SettingsViewModel>.value(value: settingsViewModel),
      ChangeNotifierProvider<StatsViewModel>.value(value: statsViewModel),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: brightness == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light,
      theme: AppTheme.getTheme(AppPresetTheme.verdigris, Brightness.light),
      darkTheme: AppTheme.getTheme(AppPresetTheme.verdigris, Brightness.dark),
      locale: const Locale('es'),
      localizationsDelegates: [
        ...GlobalMaterialLocalizations.delegates,
        AppLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

@Preview(
  name: 'Home shell — with history',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget homeWithHistoryPreview() => _previewApp(
  child: const HomePage(),
  events: _sampleEvents(),
  brightness: Brightness.dark,
);

@Preview(
  name: 'Home shell — with history (light)',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.light,
)
Widget homeWithHistoryLightPreview() => _previewApp(
  child: const HomePage(),
  events: _sampleEvents(),
  brightness: Brightness.light,
);

@Preview(
  name: 'Home shell — empty history',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget homeEmptyPreview() => _previewApp(
  child: const HomePage(),
  events: const <WashEvent>[],
  brightness: Brightness.dark,
);

@Preview(
  name: 'Stats — embedded tab',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget statsPreview() => _previewApp(
  child: Scaffold(body: StatsPage(embed: true, onAddWash: () {})),
  events: _sampleEvents(),
  brightness: Brightness.dark,
);

@Preview(
  name: 'Settings — embedded tab',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget settingsPreview() => _previewApp(
  child: const Scaffold(body: SettingsPage(embed: true)),
  events: _sampleEvents(),
  brightness: Brightness.dark,
);

@Preview(
  name: 'Settings — embedded tab (light)',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.light,
)
Widget settingsLightPreview() => _previewApp(
  child: const Scaffold(body: SettingsPage(embed: true)),
  events: _sampleEvents(),
  brightness: Brightness.light,
);

@Preview(
  name: 'Home shell — wide layout',
  group: 'Screens',
  size: Size(1280, 800),
  brightness: Brightness.dark,
)
Widget homeWidePreview() => _previewApp(
  child: const HomePage(),
  events: _sampleEvents(),
  brightness: Brightness.dark,
);

@Preview(
  name: 'Stats — empty history',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget statsEmptyPreview() => _previewApp(
  child: Scaffold(body: StatsPage(embed: true, onAddWash: () {})),
  events: const <WashEvent>[],
  brightness: Brightness.dark,
);

@Preview(
  name: 'Settings — reminders on',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget settingsRemindersOnPreview() => _previewApp(
  child: const Scaffold(body: SettingsPage(embed: true)),
  events: _sampleEvents(),
  brightness: Brightness.dark,
  remindersEnabled: true,
);

@Preview(
  name: 'About — licenses',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget aboutPreview() => _previewApp(
  child: const AboutPage(),
  events: _sampleEvents(),
  brightness: Brightness.dark,
);

@Preview(
  name: 'About — GPL text',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget aboutLicenseTextPreview() => _previewApp(
  child: const LicenseTextPage(
    title: 'GNU General Public License v3.0',
    assetPath: AboutPage.appLicenseAsset,
  ),
  events: _sampleEvents(),
  brightness: Brightness.dark,
);

@Preview(
  name: 'Day editor — existing wash',
  group: 'Sheets and dialogs',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget dayEditorExistingPreview() => _previewApp(
  child: _sheetFrame(
    WashDayEditorSheet(day: DateTime.now().subtract(const Duration(days: 1))),
  ),
  events: _sampleEvents(),
  brightness: Brightness.dark,
);

@Preview(
  name: 'Day editor — new wash',
  group: 'Sheets and dialogs',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget dayEditorNewPreview() => _previewApp(
  child: _sheetFrame(
    WashDayEditorSheet(day: DateTime.now().add(const Duration(days: 4))),
  ),
  events: _sampleEvents(),
  brightness: Brightness.dark,
);

@Preview(
  name: 'Data management sheet',
  group: 'Sheets and dialogs',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget dataManagementPreview() => _previewApp(
  child: _sheetFrame(const DataManagementSheet()),
  events: _sampleEvents(),
  brightness: Brightness.dark,
);

@Preview(
  name: 'Confirmation — clear all data',
  group: 'Sheets and dialogs',
  size: Size(390, 844),
  brightness: Brightness.dark,
)
Widget clearDataDialogPreview() {
  final strings = lookupAppLocalizations(const Locale('es'));
  return _previewApp(
    child: Scaffold(
      body: Center(
        child: ConfirmationDialog(
          title: strings.dataClearTitle,
          content: strings.dataClearMsg,
          confirmText: strings.dataClearConfirm,
          onConfirm: () {},
        ),
      ),
    ),
    events: _sampleEvents(),
    brightness: Brightness.dark,
  );
}
