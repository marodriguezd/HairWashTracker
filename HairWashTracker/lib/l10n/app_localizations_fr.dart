// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Hair Wash Tracker';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navStats => 'Statistiques';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get pageStatistics => 'Statistiques';

  @override
  String get tooltipDataMgmt => 'Gestion des données';

  @override
  String get dataImport => 'Importer une sauvegarde (JSON ou CSV)';

  @override
  String get dataExport => 'Exporter la sauvegarde (JSON)';

  @override
  String get msgImported => 'Données importées avec succès';

  @override
  String get msgExported => 'Données exportées avec succès';

  @override
  String get msgCleared => 'Toutes les données ont été effacées';

  @override
  String get msgImportError => 'Les données n’ont pas pu être importées';

  @override
  String get msgExportError => 'Les données n’ont pas pu être exportées';

  @override
  String get msgClearError => 'Les données n’ont pas pu être effacées';

  @override
  String get dataTitle => 'Gestion des données';

  @override
  String get dataExportDesc =>
      'Enregistrez tout l’historique dans un fichier JSON versionné';

  @override
  String get dataImportDesc =>
      'Restaurez depuis une sauvegarde JSON ; les CSV des versions précédentes fonctionnent aussi';

  @override
  String get dataClearAll => 'Tout effacer';

  @override
  String get dataClearConfirm => 'Effacer les données';

  @override
  String get dataClearDesc =>
      'Effacer définitivement tous les lavages enregistrés';

  @override
  String get dataClearTitle => 'Tout effacer ?';

  @override
  String get dataClearMsg =>
      'Cette action effacera définitivement tous les lavages enregistrés. Elle est irréversible.';

  @override
  String get dlgDelete => 'Supprimer';

  @override
  String get dlgCancel => 'Annuler';

  @override
  String get setAppearance => 'Apparence';

  @override
  String get setAccent => 'Couleur d’accent';

  @override
  String get setAccentSystem => 'Système';

  @override
  String get setAccentSystemDesc =>
      'Suit votre fond d’écran sur Android 12+. Sinon, utilise le préréglage choisi.';

  @override
  String get presetVerdigris => 'Vert-de-gris';

  @override
  String get presetMocha => 'Moka';

  @override
  String get presetBlossom => 'Fleur';

  @override
  String get presetMidnight => 'Minuit';

  @override
  String get presetDawn => 'Aube';

  @override
  String get presetTwilight => 'Crépuscule';

  @override
  String get presetForest => 'Forêt';

  @override
  String get presetSunset => 'Coucher de soleil';

  @override
  String get presetArctic => 'Arctique';

  @override
  String get presetWarmCoral => 'Corail chaud';

  @override
  String get presetLavender => 'Lavande';

  @override
  String get presetSage => 'Sauge';

  @override
  String get presetOcean => 'Océan';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeAuto => 'Auto';

  @override
  String get setLanguage => 'Langue';

  @override
  String get setLanguageDesc => 'Langue de l’interface, ou suivre le système.';

  @override
  String get setLangAuto => 'Automatique (Système)';

  @override
  String get setReminders => 'Rappels';

  @override
  String get setReminderWashDay => 'Me le rappeler le jour de lavage';

  @override
  String get setReminderDesc =>
      'Une seule notification le jour de lavage prévu.';

  @override
  String get setReminderTime => 'Heure du rappel';

  @override
  String get aboutSection => 'À propos';

  @override
  String get aboutTitle => 'À propos · Licences';

  @override
  String get aboutOrigin =>
      'Hair Wash Tracker est une application originale de Miguel Ángel Rodríguez Dalí (marodriguezd). C\'est un logiciel libre : vous pouvez le redistribuer et/ou le modifier selon les termes de la Licence publique générale GNU v3.0, dont le texte complet est inclus dans cette section. La police Syne incluse est sous sa propre licence, la SIL Open Font License 1.1.';

  @override
  String get aboutAppLicense => 'Licence de l\'application (GPL-3.0)';

  @override
  String get aboutFontsTitle => 'Polices incluses';

  @override
  String get aboutThirdParty => 'Licences tierces';

  @override
  String get aboutThirdPartyDesc =>
      'Licences des paquets et composants inclus dans l\'application';

  @override
  String get aboutLoadError =>
      'Le texte de la licence n\'a pas pu être chargé.';

  @override
  String get notifWashDayBody => 'Aujourd’hui est votre jour de lavage prévu';

  @override
  String get dayNote => 'Note';

  @override
  String get dayNoteHint => 'Note facultative pour ce lavage';

  @override
  String get dayProducts => 'Produits utilisés';

  @override
  String get dayProductsHint =>
      'Séparés par des virgules, p. ex. Shampooing, Masque';

  @override
  String get dayKind => 'Type de lavage';

  @override
  String get washKindSimple => 'Simple';

  @override
  String get washKindMask => 'Masque';

  @override
  String get washKindTreatment => 'Soin profond';

  @override
  String get daySave => 'Enregistrer';

  @override
  String get dayMarkWash => 'Marquer comme lavage';

  @override
  String get dayRemoveWash => 'Retirer le lavage';

  @override
  String get dayRemoveWashMsg =>
      'Cela retirera le lavage de ce jour ainsi que son type, sa note et ses produits.';

  @override
  String get widgetLastWash => 'Dernier lavage';

  @override
  String get widgetNextWash => 'Prochain lavage';

  @override
  String get widgetWashToday => 'Laver aujourd’hui';

  @override
  String get widgetWashedToday => 'Lavé aujourd’hui';

  @override
  String get widgetYesterday => 'Hier';

  @override
  String widgetDaysAgo(int days) {
    return 'Il y a $days jours';
  }

  @override
  String widgetInDays(int days) {
    return 'Dans $days jours';
  }

  @override
  String get widgetNoWashes => 'Aucun lavage pour l’instant';

  @override
  String get statsNextWash => 'Prochain lavage recommandé';

  @override
  String get statsKeepLogging => 'Continuez à enregistrer';

  @override
  String get statsDueToday => 'Aujourd’hui';

  @override
  String get statsDueTomorrow => 'Demain';

  @override
  String statsDueInDays(int days) {
    return 'Dans $days jours';
  }

  @override
  String get confLow => 'Confiance faible';

  @override
  String get confMedium => 'Confiance moyenne';

  @override
  String get confHigh => 'Confiance élevée';

  @override
  String get statsCalcDesc =>
      'Calculé à partir de votre modèle EWMA et de votre rythme récent';

  @override
  String get statsCadence => 'Rythme habituel';

  @override
  String get statsInterval => 'Intervalle';

  @override
  String get statsEwma => 'Cadence EWMA';

  @override
  String get statsTrend => 'Tendance';

  @override
  String get statsRecentPace => 'Rythme récent';

  @override
  String get statsAverage => 'Moyenne';

  @override
  String get statsMedian => 'Médiane';

  @override
  String get trendUp => 'En hausse';

  @override
  String get trendDown => 'En baisse';

  @override
  String get trendFlat => 'Stable';

  @override
  String get statsVolume => 'Aperçu du volume';

  @override
  String get statsAllTime => 'Total';

  @override
  String get statsThisWeek => 'Cette semaine';

  @override
  String get statsThisMonth => 'Ce mois-ci';

  @override
  String get statsTreatedSection => 'Masques et soins';

  @override
  String get statsTreatedTotal => 'Traités';

  @override
  String get statsTreatedInterval => 'Intervalle moyen';

  @override
  String get statsTreatedLast => 'Dernier';

  @override
  String get statsTreatedToday => 'Aujourd\'hui';

  @override
  String get statsTreatedYesterday => 'Hier';

  @override
  String statsTreatedDaysAgo(int days) {
    return 'Il y a $days jours';
  }

  @override
  String get statsCurrentStreak => 'Série actuelle';

  @override
  String get statsBestStreak => 'Meilleure série';

  @override
  String get statsStreakUnit => 'lavages';

  @override
  String get statsIntervalChart => 'Historique des intervalles';

  @override
  String get statsIntervalsSummary => 'Intervalles entre les lavages en jours';

  @override
  String get monthTitle => 'Lavages ce mois-ci';

  @override
  String get emptyNoWashes => 'Aucun lavage pour l’instant';

  @override
  String get emptyNoWashesMsg =>
      'Commencez à suivre vos lavages pour voir vos progrès ici.';

  @override
  String get emptyAddFirst => 'Ajouter le premier lavage';
}
