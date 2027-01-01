import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hair Wash Tracker'**
  String get appTitle;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @pageStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get pageStatistics;

  /// No description provided for @tooltipDataMgmt.
  ///
  /// In en, this message translates to:
  /// **'Data management'**
  String get tooltipDataMgmt;

  /// No description provided for @dataImport.
  ///
  /// In en, this message translates to:
  /// **'Import backup (JSON or CSV)'**
  String get dataImport;

  /// No description provided for @dataExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup (JSON)'**
  String get dataExport;

  /// No description provided for @msgImported.
  ///
  /// In en, this message translates to:
  /// **'Data imported successfully'**
  String get msgImported;

  /// No description provided for @msgExported.
  ///
  /// In en, this message translates to:
  /// **'Data exported successfully'**
  String get msgExported;

  /// No description provided for @msgCleared.
  ///
  /// In en, this message translates to:
  /// **'All data has been cleared'**
  String get msgCleared;

  /// No description provided for @msgImportError.
  ///
  /// In en, this message translates to:
  /// **'Data could not be imported'**
  String get msgImportError;

  /// No description provided for @msgExportError.
  ///
  /// In en, this message translates to:
  /// **'Data could not be exported'**
  String get msgExportError;

  /// No description provided for @msgClearError.
  ///
  /// In en, this message translates to:
  /// **'Data could not be cleared'**
  String get msgClearError;

  /// No description provided for @dataTitle.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataTitle;

  /// No description provided for @dataExportDesc.
  ///
  /// In en, this message translates to:
  /// **'Save the full routine history as a versioned JSON file'**
  String get dataExportDesc;

  /// No description provided for @dataImportDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore from a JSON backup; CSV backups from older versions also work'**
  String get dataImportDesc;

  /// No description provided for @dataClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all data'**
  String get dataClearAll;

  /// No description provided for @dataClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear data'**
  String get dataClearConfirm;

  /// No description provided for @dataClearDesc.
  ///
  /// In en, this message translates to:
  /// **'Permanently erase all logged washes on device'**
  String get dataClearDesc;

  /// No description provided for @dataClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all data?'**
  String get dataClearTitle;

  /// No description provided for @dataClearMsg.
  ///
  /// In en, this message translates to:
  /// **'This action will permanently erase all logged hair washes. It cannot be undone.'**
  String get dataClearMsg;

  /// No description provided for @dlgDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get dlgDelete;

  /// No description provided for @dlgCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dlgCancel;

  /// No description provided for @setAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get setAppearance;

  /// No description provided for @setAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get setAccent;

  /// No description provided for @setAccentSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get setAccentSystem;

  /// No description provided for @setAccentSystemDesc.
  ///
  /// In en, this message translates to:
  /// **'Follows your wallpaper on Android 12+. Falls back to the selected preset otherwise.'**
  String get setAccentSystemDesc;

  /// No description provided for @presetVerdigris.
  ///
  /// In en, this message translates to:
  /// **'Verdigris'**
  String get presetVerdigris;

  /// No description provided for @presetMocha.
  ///
  /// In en, this message translates to:
  /// **'Mocha'**
  String get presetMocha;

  /// No description provided for @presetBlossom.
  ///
  /// In en, this message translates to:
  /// **'Blossom'**
  String get presetBlossom;

  /// No description provided for @presetMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get presetMidnight;

  /// No description provided for @presetDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get presetDawn;

  /// No description provided for @presetTwilight.
  ///
  /// In en, this message translates to:
  /// **'Twilight'**
  String get presetTwilight;

  /// No description provided for @presetForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get presetForest;

  /// No description provided for @presetSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get presetSunset;

  /// No description provided for @presetArctic.
  ///
  /// In en, this message translates to:
  /// **'Arctic'**
  String get presetArctic;

  /// No description provided for @presetWarmCoral.
  ///
  /// In en, this message translates to:
  /// **'Warm Coral'**
  String get presetWarmCoral;

  /// No description provided for @presetLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get presetLavender;

  /// No description provided for @presetSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get presetSage;

  /// No description provided for @presetOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get presetOcean;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @setLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get setLanguage;

  /// No description provided for @setLanguageDesc.
  ///
  /// In en, this message translates to:
  /// **'Interface language, or follow the system.'**
  String get setLanguageDesc;

  /// No description provided for @setLangAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic (System)'**
  String get setLangAuto;

  /// No description provided for @setReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get setReminders;

  /// No description provided for @setReminderWashDay.
  ///
  /// In en, this message translates to:
  /// **'Remind me on wash day'**
  String get setReminderWashDay;

  /// No description provided for @setReminderDesc.
  ///
  /// In en, this message translates to:
  /// **'A single notification on the predicted wash day.'**
  String get setReminderDesc;

  /// No description provided for @setReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get setReminderTime;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About · Licenses'**
  String get aboutTitle;

  /// No description provided for @aboutOrigin.
  ///
  /// In en, this message translates to:
  /// **'Hair Wash Tracker is an original app by Miguel Ángel Rodríguez Dalí (marodriguezd). It is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License v3.0, whose full text is included in this section. The bundled Syne typeface is licensed separately, under the SIL Open Font License 1.1.'**
  String get aboutOrigin;

  /// No description provided for @aboutAppLicense.
  ///
  /// In en, this message translates to:
  /// **'App license (GPL-3.0)'**
  String get aboutAppLicense;

  /// No description provided for @aboutFontsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bundled fonts'**
  String get aboutFontsTitle;

  /// No description provided for @aboutThirdParty.
  ///
  /// In en, this message translates to:
  /// **'Third-party licenses'**
  String get aboutThirdParty;

  /// No description provided for @aboutThirdPartyDesc.
  ///
  /// In en, this message translates to:
  /// **'Licenses of the packages and components included in the app'**
  String get aboutThirdPartyDesc;

  /// No description provided for @aboutLoadError.
  ///
  /// In en, this message translates to:
  /// **'The license text could not be loaded.'**
  String get aboutLoadError;

  /// No description provided for @notifWashDayBody.
  ///
  /// In en, this message translates to:
  /// **'Today is your predicted wash day'**
  String get notifWashDayBody;

  /// No description provided for @dayNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get dayNote;

  /// No description provided for @dayNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional note for this wash'**
  String get dayNoteHint;

  /// No description provided for @dayProducts.
  ///
  /// In en, this message translates to:
  /// **'Products used'**
  String get dayProducts;

  /// No description provided for @dayProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated, e.g. Shampoo, Hair mask'**
  String get dayProductsHint;

  /// No description provided for @dayKind.
  ///
  /// In en, this message translates to:
  /// **'Wash type'**
  String get dayKind;

  /// No description provided for @washKindSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get washKindSimple;

  /// No description provided for @washKindMask.
  ///
  /// In en, this message translates to:
  /// **'Hair mask'**
  String get washKindMask;

  /// No description provided for @washKindTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get washKindTreatment;

  /// No description provided for @daySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get daySave;

  /// No description provided for @dayMarkWash.
  ///
  /// In en, this message translates to:
  /// **'Mark as wash'**
  String get dayMarkWash;

  /// No description provided for @dayRemoveWash.
  ///
  /// In en, this message translates to:
  /// **'Remove wash'**
  String get dayRemoveWash;

  /// No description provided for @dayRemoveWashMsg.
  ///
  /// In en, this message translates to:
  /// **'This will remove the wash for this day together with its kind, note and products.'**
  String get dayRemoveWashMsg;

  /// No description provided for @widgetLastWash.
  ///
  /// In en, this message translates to:
  /// **'Last wash'**
  String get widgetLastWash;

  /// No description provided for @widgetNextWash.
  ///
  /// In en, this message translates to:
  /// **'Next wash'**
  String get widgetNextWash;

  /// No description provided for @widgetWashToday.
  ///
  /// In en, this message translates to:
  /// **'Wash today'**
  String get widgetWashToday;

  /// No description provided for @widgetWashedToday.
  ///
  /// In en, this message translates to:
  /// **'Washed today'**
  String get widgetWashedToday;

  /// No description provided for @widgetYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get widgetYesterday;

  /// How long ago the last wash was, for the home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String widgetDaysAgo(int days);

  /// How far away the next wash is, for the home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String widgetInDays(int days);

  /// No description provided for @widgetNoWashes.
  ///
  /// In en, this message translates to:
  /// **'No washes yet'**
  String get widgetNoWashes;

  /// No description provided for @statsNextWash.
  ///
  /// In en, this message translates to:
  /// **'Next Recommended Wash'**
  String get statsNextWash;

  /// No description provided for @statsKeepLogging.
  ///
  /// In en, this message translates to:
  /// **'Keep logging washes'**
  String get statsKeepLogging;

  /// No description provided for @statsDueToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statsDueToday;

  /// No description provided for @statsDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get statsDueTomorrow;

  /// Relative due label for the next wash on the stats page.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String statsDueInDays(int days);

  /// No description provided for @confLow.
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get confLow;

  /// No description provided for @confMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium confidence'**
  String get confMedium;

  /// No description provided for @confHigh.
  ///
  /// In en, this message translates to:
  /// **'High confidence'**
  String get confHigh;

  /// No description provided for @statsCalcDesc.
  ///
  /// In en, this message translates to:
  /// **'Calculated from your EWMA routine model and recent washing cadence'**
  String get statsCalcDesc;

  /// No description provided for @statsCadence.
  ///
  /// In en, this message translates to:
  /// **'Routine cadence'**
  String get statsCadence;

  /// No description provided for @statsInterval.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get statsInterval;

  /// No description provided for @statsEwma.
  ///
  /// In en, this message translates to:
  /// **'EWMA cadence'**
  String get statsEwma;

  /// No description provided for @statsTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get statsTrend;

  /// No description provided for @statsRecentPace.
  ///
  /// In en, this message translates to:
  /// **'Recent pace'**
  String get statsRecentPace;

  /// No description provided for @statsAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statsAverage;

  /// No description provided for @statsMedian.
  ///
  /// In en, this message translates to:
  /// **'Median'**
  String get statsMedian;

  /// No description provided for @trendUp.
  ///
  /// In en, this message translates to:
  /// **'Increasing'**
  String get trendUp;

  /// No description provided for @trendDown.
  ///
  /// In en, this message translates to:
  /// **'Decreasing'**
  String get trendDown;

  /// No description provided for @trendFlat.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get trendFlat;

  /// No description provided for @statsVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume overview'**
  String get statsVolume;

  /// No description provided for @statsAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get statsAllTime;

  /// No description provided for @statsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get statsThisWeek;

  /// No description provided for @statsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get statsThisMonth;

  /// No description provided for @statsTreatedSection.
  ///
  /// In en, this message translates to:
  /// **'Masks & treatments'**
  String get statsTreatedSection;

  /// No description provided for @statsTreatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Treated'**
  String get statsTreatedTotal;

  /// No description provided for @statsTreatedInterval.
  ///
  /// In en, this message translates to:
  /// **'Average gap'**
  String get statsTreatedInterval;

  /// No description provided for @statsTreatedLast.
  ///
  /// In en, this message translates to:
  /// **'Last one'**
  String get statsTreatedLast;

  /// No description provided for @statsTreatedToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statsTreatedToday;

  /// No description provided for @statsTreatedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get statsTreatedYesterday;

  /// Relative label for the last treated wash on the stats page.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String statsTreatedDaysAgo(int days);

  /// No description provided for @statsCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get statsCurrentStreak;

  /// No description provided for @statsBestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get statsBestStreak;

  /// No description provided for @statsStreakUnit.
  ///
  /// In en, this message translates to:
  /// **'washes'**
  String get statsStreakUnit;

  /// No description provided for @statsIntervalChart.
  ///
  /// In en, this message translates to:
  /// **'Interval history'**
  String get statsIntervalChart;

  /// No description provided for @statsIntervalsSummary.
  ///
  /// In en, this message translates to:
  /// **'Intervals between washes in days'**
  String get statsIntervalsSummary;

  /// No description provided for @monthTitle.
  ///
  /// In en, this message translates to:
  /// **'Washes This Month'**
  String get monthTitle;

  /// No description provided for @emptyNoWashes.
  ///
  /// In en, this message translates to:
  /// **'No Washes Yet'**
  String get emptyNoWashes;

  /// No description provided for @emptyNoWashesMsg.
  ///
  /// In en, this message translates to:
  /// **'Start tracking your hair wash routine to see your progress here.'**
  String get emptyNoWashesMsg;

  /// No description provided for @emptyAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add First Wash'**
  String get emptyAddFirst;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
