// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hair Wash Tracker';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get pageStatistics => 'Statistics';

  @override
  String get tooltipDataMgmt => 'Data management';

  @override
  String get dataImport => 'Import backup (JSON or CSV)';

  @override
  String get dataExport => 'Export backup (JSON)';

  @override
  String get msgImported => 'Data imported successfully';

  @override
  String get msgExported => 'Data exported successfully';

  @override
  String get msgCleared => 'All data has been cleared';

  @override
  String get msgImportError => 'Data could not be imported';

  @override
  String get msgExportError => 'Data could not be exported';

  @override
  String get msgClearError => 'Data could not be cleared';

  @override
  String get dataTitle => 'Data Management';

  @override
  String get dataExportDesc =>
      'Save the full routine history as a versioned JSON file';

  @override
  String get dataImportDesc =>
      'Restore from a JSON backup; CSV backups from older versions also work';

  @override
  String get dataClearAll => 'Clear all data';

  @override
  String get dataClearConfirm => 'Clear data';

  @override
  String get dataClearDesc => 'Permanently erase all logged washes on device';

  @override
  String get dataClearTitle => 'Clear all data?';

  @override
  String get dataClearMsg =>
      'This action will permanently erase all logged hair washes. It cannot be undone.';

  @override
  String get dlgDelete => 'Delete';

  @override
  String get dlgCancel => 'Cancel';

  @override
  String get setAppearance => 'Appearance';

  @override
  String get setAccent => 'Accent color';

  @override
  String get setAccentSystem => 'System';

  @override
  String get setAccentSystemDesc =>
      'Follows your wallpaper on Android 12+. Falls back to the selected preset otherwise.';

  @override
  String get presetVerdigris => 'Verdigris';

  @override
  String get presetMocha => 'Mocha';

  @override
  String get presetBlossom => 'Blossom';

  @override
  String get presetMidnight => 'Midnight';

  @override
  String get presetDawn => 'Dawn';

  @override
  String get presetTwilight => 'Twilight';

  @override
  String get presetForest => 'Forest';

  @override
  String get presetSunset => 'Sunset';

  @override
  String get presetArctic => 'Arctic';

  @override
  String get presetWarmCoral => 'Warm Coral';

  @override
  String get presetLavender => 'Lavender';

  @override
  String get presetSage => 'Sage';

  @override
  String get presetOcean => 'Ocean';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeAuto => 'Auto';

  @override
  String get setLanguage => 'Language';

  @override
  String get setLanguageDesc => 'Interface language, or follow the system.';

  @override
  String get setLangAuto => 'Automatic (System)';

  @override
  String get setReminders => 'Reminders';

  @override
  String get setReminderWashDay => 'Remind me on wash day';

  @override
  String get setReminderDesc =>
      'A single notification on the predicted wash day.';

  @override
  String get setReminderTime => 'Reminder time';

  @override
  String get aboutSection => 'About';

  @override
  String get aboutTitle => 'About · Licenses';

  @override
  String get aboutOrigin =>
      'Hair Wash Tracker is an original app by Miguel Ángel Rodríguez Dalí (marodriguezd). It is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License v3.0, whose full text is included in this section. The bundled Syne typeface is licensed separately, under the SIL Open Font License 1.1.';

  @override
  String get aboutAppLicense => 'App license (GPL-3.0)';

  @override
  String get aboutFontsTitle => 'Bundled fonts';

  @override
  String get aboutThirdParty => 'Third-party licenses';

  @override
  String get aboutThirdPartyDesc =>
      'Licenses of the packages and components included in the app';

  @override
  String get aboutLoadError => 'The license text could not be loaded.';

  @override
  String get notifWashDayBody => 'Today is your predicted wash day';

  @override
  String get dayNote => 'Note';

  @override
  String get dayNoteHint => 'Optional note for this wash';

  @override
  String get dayProducts => 'Products used';

  @override
  String get dayProductsHint => 'Comma-separated, e.g. Shampoo, Hair mask';

  @override
  String get dayKind => 'Wash type';

  @override
  String get washKindSimple => 'Simple';

  @override
  String get washKindMask => 'Hair mask';

  @override
  String get washKindTreatment => 'Treatment';

  @override
  String get daySave => 'Save';

  @override
  String get dayMarkWash => 'Mark as wash';

  @override
  String get dayRemoveWash => 'Remove wash';

  @override
  String get dayRemoveWashMsg =>
      'This will remove the wash for this day together with its kind, note and products.';

  @override
  String get widgetLastWash => 'Last wash';

  @override
  String get widgetNextWash => 'Next wash';

  @override
  String get widgetWashToday => 'Wash today';

  @override
  String get widgetWashedToday => 'Washed today';

  @override
  String get widgetYesterday => 'Yesterday';

  @override
  String widgetDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String widgetInDays(int days) {
    return 'In $days days';
  }

  @override
  String get widgetNoWashes => 'No washes yet';

  @override
  String get statsNextWash => 'Next Recommended Wash';

  @override
  String get statsKeepLogging => 'Keep logging washes';

  @override
  String get statsDueToday => 'Today';

  @override
  String get statsDueTomorrow => 'Tomorrow';

  @override
  String statsDueInDays(int days) {
    return 'In $days days';
  }

  @override
  String get confLow => 'Low confidence';

  @override
  String get confMedium => 'Medium confidence';

  @override
  String get confHigh => 'High confidence';

  @override
  String get statsCalcDesc =>
      'Calculated from your EWMA routine model and recent washing cadence';

  @override
  String get statsCadence => 'Routine cadence';

  @override
  String get statsInterval => 'Interval';

  @override
  String get statsEwma => 'EWMA cadence';

  @override
  String get statsTrend => 'Trend';

  @override
  String get statsRecentPace => 'Recent pace';

  @override
  String get statsAverage => 'Average';

  @override
  String get statsMedian => 'Median';

  @override
  String get trendUp => 'Increasing';

  @override
  String get trendDown => 'Decreasing';

  @override
  String get trendFlat => 'Stable';

  @override
  String get statsVolume => 'Volume overview';

  @override
  String get statsAllTime => 'All time';

  @override
  String get statsThisWeek => 'This week';

  @override
  String get statsThisMonth => 'This month';

  @override
  String get statsTreatedSection => 'Masks & treatments';

  @override
  String get statsTreatedTotal => 'Treated';

  @override
  String get statsTreatedInterval => 'Average gap';

  @override
  String get statsTreatedLast => 'Last one';

  @override
  String get statsTreatedToday => 'Today';

  @override
  String get statsTreatedYesterday => 'Yesterday';

  @override
  String statsTreatedDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get statsCurrentStreak => 'Current streak';

  @override
  String get statsBestStreak => 'Best streak';

  @override
  String get statsStreakUnit => 'washes';

  @override
  String get statsIntervalChart => 'Interval history';

  @override
  String get statsIntervalsSummary => 'Intervals between washes in days';

  @override
  String get monthTitle => 'Washes This Month';

  @override
  String get emptyNoWashes => 'No Washes Yet';

  @override
  String get emptyNoWashesMsg =>
      'Start tracking your hair wash routine to see your progress here.';

  @override
  String get emptyAddFirst => 'Add First Wash';
}
