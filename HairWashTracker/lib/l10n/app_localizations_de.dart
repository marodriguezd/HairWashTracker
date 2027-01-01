// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Hair Wash Tracker';

  @override
  String get navCalendar => 'Kalender';

  @override
  String get navStats => 'Statistiken';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get pageStatistics => 'Statistiken';

  @override
  String get tooltipDataMgmt => 'Datenverwaltung';

  @override
  String get dataImport => 'Sicherung importieren (JSON oder CSV)';

  @override
  String get dataExport => 'Sicherung exportieren (JSON)';

  @override
  String get msgImported => 'Daten erfolgreich importiert';

  @override
  String get msgExported => 'Daten erfolgreich exportiert';

  @override
  String get msgCleared => 'Alle Daten wurden gelöscht';

  @override
  String get msgImportError => 'Die Daten konnten nicht importiert werden';

  @override
  String get msgExportError => 'Die Daten konnten nicht exportiert werden';

  @override
  String get msgClearError => 'Die Daten konnten nicht gelöscht werden';

  @override
  String get dataTitle => 'Datenverwaltung';

  @override
  String get dataExportDesc =>
      'Den gesamten Verlauf als versionierte JSON-Datei speichern';

  @override
  String get dataImportDesc =>
      'Aus einer JSON-Sicherung wiederherstellen; CSV aus älteren Versionen funktioniert auch';

  @override
  String get dataClearAll => 'Alle Daten löschen';

  @override
  String get dataClearConfirm => 'Daten löschen';

  @override
  String get dataClearDesc => 'Alle protokollierten Wäschen endgültig löschen';

  @override
  String get dataClearTitle => 'Alle Daten löschen?';

  @override
  String get dataClearMsg =>
      'Diese Aktion löscht alle protokollierten Haarwäschen endgültig. Sie kann nicht rückgängig gemacht werden.';

  @override
  String get dlgDelete => 'Löschen';

  @override
  String get dlgCancel => 'Abbrechen';

  @override
  String get setAppearance => 'Darstellung';

  @override
  String get setAccent => 'Akzentfarbe';

  @override
  String get setAccentSystem => 'System';

  @override
  String get setAccentSystemDesc =>
      'Folgt deinem Hintergrundbild ab Android 12+. Sonst gilt die gewählte Vorgabe.';

  @override
  String get presetVerdigris => 'Grünspan';

  @override
  String get presetMocha => 'Mokka';

  @override
  String get presetBlossom => 'Blüte';

  @override
  String get presetMidnight => 'Mitternacht';

  @override
  String get presetDawn => 'Morgengrauen';

  @override
  String get presetTwilight => 'Dämmerung';

  @override
  String get presetForest => 'Wald';

  @override
  String get presetSunset => 'Sonnenuntergang';

  @override
  String get presetArctic => 'Arktis';

  @override
  String get presetWarmCoral => 'Warme Koralle';

  @override
  String get presetLavender => 'Lavendel';

  @override
  String get presetSage => 'Salbei';

  @override
  String get presetOcean => 'Ozean';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeAuto => 'Auto';

  @override
  String get setLanguage => 'Sprache';

  @override
  String get setLanguageDesc => 'Sprache der Oberfläche oder System folgen.';

  @override
  String get setLangAuto => 'Automatisch (System)';

  @override
  String get setReminders => 'Erinnerungen';

  @override
  String get setReminderWashDay => 'Am Waschtag erinnern';

  @override
  String get setReminderDesc =>
      'Eine einzige Benachrichtigung am vorhergesagten Waschtag.';

  @override
  String get setReminderTime => 'Erinnerungszeit';

  @override
  String get aboutSection => 'Info';

  @override
  String get aboutTitle => 'Info · Lizenzen';

  @override
  String get aboutOrigin =>
      'Hair Wash Tracker ist eine Original-App von Miguel Ángel Rodríguez Dalí (marodriguezd). Sie ist freie Software: Du kannst sie unter den Bedingungen der GNU General Public License v3.0 weiterverbreiten und/oder verändern; der vollständige Lizenztext ist in diesem Abschnitt enthalten. Die mitgelieferte Schrift Syne steht gesondert unter der SIL Open Font License 1.1.';

  @override
  String get aboutAppLicense => 'App-Lizenz (GPL-3.0)';

  @override
  String get aboutFontsTitle => 'Mitgelieferte Schriften';

  @override
  String get aboutThirdParty => 'Lizenzen Dritter';

  @override
  String get aboutThirdPartyDesc =>
      'Lizenzen der in der App enthaltenen Pakete und Komponenten';

  @override
  String get aboutLoadError => 'Der Lizenztext konnte nicht geladen werden.';

  @override
  String get notifWashDayBody => 'Heute ist dein vorhergesagter Waschtag';

  @override
  String get dayNote => 'Notiz';

  @override
  String get dayNoteHint => 'Optionale Notiz zu dieser Wäsche';

  @override
  String get dayProducts => 'Verwendete Produkte';

  @override
  String get dayProductsHint =>
      'Durch Kommas getrennt, z. B. Shampoo, Haarmaske';

  @override
  String get dayKind => 'Waschart';

  @override
  String get washKindSimple => 'Einfach';

  @override
  String get washKindMask => 'Haarmaske';

  @override
  String get washKindTreatment => 'Haarkur';

  @override
  String get daySave => 'Speichern';

  @override
  String get dayMarkWash => 'Als Wäsche markieren';

  @override
  String get dayRemoveWash => 'Wäsche entfernen';

  @override
  String get dayRemoveWashMsg =>
      'Dadurch werden die Wäsche dieses Tages samt Art, Notiz und Produkten entfernt.';

  @override
  String get widgetLastWash => 'Letzte Wäsche';

  @override
  String get widgetNextWash => 'Nächste Wäsche';

  @override
  String get widgetWashToday => 'Heute waschen';

  @override
  String get widgetWashedToday => 'Heute gewaschen';

  @override
  String get widgetYesterday => 'Gestern';

  @override
  String widgetDaysAgo(int days) {
    return 'Vor $days Tagen';
  }

  @override
  String widgetInDays(int days) {
    return 'In $days Tagen';
  }

  @override
  String get widgetNoWashes => 'Noch keine Wäschen';

  @override
  String get statsNextWash => 'Nächste empfohlene Wäsche';

  @override
  String get statsKeepLogging => 'Weiter protokollieren';

  @override
  String get statsDueToday => 'Heute';

  @override
  String get statsDueTomorrow => 'Morgen';

  @override
  String statsDueInDays(int days) {
    return 'In $days Tagen';
  }

  @override
  String get confLow => 'Geringe Konfidenz';

  @override
  String get confMedium => 'Mittlere Konfidenz';

  @override
  String get confHigh => 'Hohe Konfidenz';

  @override
  String get statsCalcDesc =>
      'Aus deinem EWMA-Modell und deinem Waschrhythmus berechnet';

  @override
  String get statsCadence => 'Waschrhythmus';

  @override
  String get statsInterval => 'Intervall';

  @override
  String get statsEwma => 'EWMA-Rhythmus';

  @override
  String get statsTrend => 'Trend';

  @override
  String get statsRecentPace => 'Aktuelles Tempo';

  @override
  String get statsAverage => 'Durchschnitt';

  @override
  String get statsMedian => 'Median';

  @override
  String get trendUp => 'Steigend';

  @override
  String get trendDown => 'Fallend';

  @override
  String get trendFlat => 'Stabil';

  @override
  String get statsVolume => 'Mengenübersicht';

  @override
  String get statsAllTime => 'Gesamt';

  @override
  String get statsThisWeek => 'Diese Woche';

  @override
  String get statsThisMonth => 'Dieser Monat';

  @override
  String get statsTreatedSection => 'Masken & Kuren';

  @override
  String get statsTreatedTotal => 'Behandelt';

  @override
  String get statsTreatedInterval => 'Ø Abstand';

  @override
  String get statsTreatedLast => 'Letzte';

  @override
  String get statsTreatedToday => 'Heute';

  @override
  String get statsTreatedYesterday => 'Gestern';

  @override
  String statsTreatedDaysAgo(int days) {
    return 'Vor $days Tagen';
  }

  @override
  String get statsCurrentStreak => 'Aktuelle Serie';

  @override
  String get statsBestStreak => 'Beste Serie';

  @override
  String get statsStreakUnit => 'Wäschen';

  @override
  String get statsIntervalChart => 'Intervallverlauf';

  @override
  String get statsIntervalsSummary =>
      'Intervalle zwischen den Wäschen in Tagen';

  @override
  String get monthTitle => 'Wäschen diesen Monat';

  @override
  String get emptyNoWashes => 'Noch keine Wäschen';

  @override
  String get emptyNoWashesMsg =>
      'Protokolliere deine Haarwäschen, um deinen Fortschritt hier zu sehen.';

  @override
  String get emptyAddFirst => 'Erste Wäsche eintragen';
}
