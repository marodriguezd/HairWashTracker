// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Hair Wash Tracker';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navStats => 'Statistiche';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get pageStatistics => 'Statistiche';

  @override
  String get tooltipDataMgmt => 'Gestione dati';

  @override
  String get dataImport => 'Importa backup (JSON o CSV)';

  @override
  String get dataExport => 'Esporta backup (JSON)';

  @override
  String get msgImported => 'Dati importati correttamente';

  @override
  String get msgExported => 'Dati esportati correttamente';

  @override
  String get msgCleared => 'Tutti i dati sono stati cancellati';

  @override
  String get msgImportError => 'Impossibile importare i dati';

  @override
  String get msgExportError => 'Impossibile esportare i dati';

  @override
  String get msgClearError => 'Impossibile cancellare i dati';

  @override
  String get dataTitle => 'Gestione dati';

  @override
  String get dataExportDesc =>
      'Salva tutto lo storico come file JSON con versione';

  @override
  String get dataImportDesc =>
      'Ripristina da un backup JSON; funzionano anche i CSV delle versioni precedenti';

  @override
  String get dataClearAll => 'Cancella tutti i dati';

  @override
  String get dataClearConfirm => 'Cancella dati';

  @override
  String get dataClearDesc =>
      'Cancella definitivamente tutti i lavaggi registrati';

  @override
  String get dataClearTitle => 'Cancellare tutti i dati?';

  @override
  String get dataClearMsg =>
      'Questa azione cancellerà definitivamente tutti i lavaggi registrati. Non può essere annullata.';

  @override
  String get dlgDelete => 'Elimina';

  @override
  String get dlgCancel => 'Annulla';

  @override
  String get setAppearance => 'Aspetto';

  @override
  String get setAccent => 'Colore accento';

  @override
  String get setAccentSystem => 'Sistema';

  @override
  String get setAccentSystemDesc =>
      'Segue lo sfondo su Android 12+. Altrimenti usa il preset scelto.';

  @override
  String get presetVerdigris => 'Verderame';

  @override
  String get presetMocha => 'Mocha';

  @override
  String get presetBlossom => 'Fiore';

  @override
  String get presetMidnight => 'Mezzanotte';

  @override
  String get presetDawn => 'Alba';

  @override
  String get presetTwilight => 'Crepuscolo';

  @override
  String get presetForest => 'Foresta';

  @override
  String get presetSunset => 'Tramonto';

  @override
  String get presetArctic => 'Artico';

  @override
  String get presetWarmCoral => 'Corallo caldo';

  @override
  String get presetLavender => 'Lavanda';

  @override
  String get presetSage => 'Salvia';

  @override
  String get presetOcean => 'Oceano';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeAuto => 'Auto';

  @override
  String get setLanguage => 'Lingua';

  @override
  String get setLanguageDesc =>
      'Lingua dell’interfaccia, oppure segui il sistema.';

  @override
  String get setLangAuto => 'Automatico (Sistema)';

  @override
  String get setReminders => 'Promemoria';

  @override
  String get setReminderWashDay => 'Ricordamelo il giorno del lavaggio';

  @override
  String get setReminderDesc =>
      'Un’unica notifica il giorno del lavaggio previsto.';

  @override
  String get setReminderTime => 'Ora del promemoria';

  @override
  String get aboutSection => 'Informazioni';

  @override
  String get aboutTitle => 'Informazioni · Licenze';

  @override
  String get aboutOrigin =>
      'Hair Wash Tracker è un\'app originale di Miguel Ángel Rodríguez Dalí (marodriguezd). È software libero: puoi ridistribuirlo e/o modificarlo secondo i termini della GNU General Public License v3.0, il cui testo completo è incluso in questa sezione. Il carattere Syne incluso ha la sua licenza, la SIL Open Font License 1.1.';

  @override
  String get aboutAppLicense => 'Licenza dell\'app (GPL-3.0)';

  @override
  String get aboutFontsTitle => 'Caratteri inclusi';

  @override
  String get aboutThirdParty => 'Licenze di terze parti';

  @override
  String get aboutThirdPartyDesc =>
      'Licenze dei pacchetti e dei componenti inclusi nell\'app';

  @override
  String get aboutLoadError => 'Impossibile caricare il testo della licenza.';

  @override
  String get notifWashDayBody => 'Oggi è il tuo giorno di lavaggio previsto';

  @override
  String get dayNote => 'Nota';

  @override
  String get dayNoteHint => 'Nota facoltativa per questo lavaggio';

  @override
  String get dayProducts => 'Prodotti usati';

  @override
  String get dayProductsHint => 'Separati da virgole, es. Shampoo, Maschera';

  @override
  String get dayKind => 'Tipo di lavaggio';

  @override
  String get washKindSimple => 'Semplice';

  @override
  String get washKindMask => 'Maschera';

  @override
  String get washKindTreatment => 'Trattamento';

  @override
  String get daySave => 'Salva';

  @override
  String get dayMarkWash => 'Segna come lavaggio';

  @override
  String get dayRemoveWash => 'Rimuovi lavaggio';

  @override
  String get dayRemoveWashMsg =>
      'Verrà rimosso il lavaggio di questo giorno insieme a tipo, nota e prodotti.';

  @override
  String get widgetLastWash => 'Ultimo lavaggio';

  @override
  String get widgetNextWash => 'Prossimo lavaggio';

  @override
  String get widgetWashToday => 'Lava oggi';

  @override
  String get widgetWashedToday => 'Lavato oggi';

  @override
  String get widgetYesterday => 'Ieri';

  @override
  String widgetDaysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String widgetInDays(int days) {
    return 'Tra $days giorni';
  }

  @override
  String get widgetNoWashes => 'Nessun lavaggio ancora';

  @override
  String get statsNextWash => 'Prossimo lavaggio consigliato';

  @override
  String get statsKeepLogging => 'Continua a registrare';

  @override
  String get statsDueToday => 'Oggi';

  @override
  String get statsDueTomorrow => 'Domani';

  @override
  String statsDueInDays(int days) {
    return 'Tra $days giorni';
  }

  @override
  String get confLow => 'Affidabilità bassa';

  @override
  String get confMedium => 'Affidabilità media';

  @override
  String get confHigh => 'Affidabilità alta';

  @override
  String get statsCalcDesc =>
      'Calcolato dal tuo modello EWMA e dal ritmo recente';

  @override
  String get statsCadence => 'Ritmo abituale';

  @override
  String get statsInterval => 'Intervallo';

  @override
  String get statsEwma => 'Cadenza EWMA';

  @override
  String get statsTrend => 'Tendenza';

  @override
  String get statsRecentPace => 'Ritmo recente';

  @override
  String get statsAverage => 'Media';

  @override
  String get statsMedian => 'Mediana';

  @override
  String get trendUp => 'In aumento';

  @override
  String get trendDown => 'In diminuzione';

  @override
  String get trendFlat => 'Stabile';

  @override
  String get statsVolume => 'Panoramica volumi';

  @override
  String get statsAllTime => 'Totale';

  @override
  String get statsThisWeek => 'Questa settimana';

  @override
  String get statsThisMonth => 'Questo mese';

  @override
  String get statsTreatedSection => 'Maschere e trattamenti';

  @override
  String get statsTreatedTotal => 'Trattati';

  @override
  String get statsTreatedInterval => 'Intervallo medio';

  @override
  String get statsTreatedLast => 'Ultima';

  @override
  String get statsTreatedToday => 'Oggi';

  @override
  String get statsTreatedYesterday => 'Ieri';

  @override
  String statsTreatedDaysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String get statsCurrentStreak => 'Serie attuale';

  @override
  String get statsBestStreak => 'Serie migliore';

  @override
  String get statsStreakUnit => 'lavaggi';

  @override
  String get statsIntervalChart => 'Storico degli intervalli';

  @override
  String get statsIntervalsSummary => 'Intervalli tra i lavaggi in giorni';

  @override
  String get monthTitle => 'Lavaggi questo mese';

  @override
  String get emptyNoWashes => 'Nessun lavaggio ancora';

  @override
  String get emptyNoWashesMsg =>
      'Inizia a registrare i lavaggi per vedere i tuoi progressi qui.';

  @override
  String get emptyAddFirst => 'Aggiungi il primo lavaggio';
}
