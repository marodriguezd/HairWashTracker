// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Hair Wash Tracker';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navStats => 'Estadísticas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get pageStatistics => 'Estadísticas';

  @override
  String get tooltipDataMgmt => 'Gestión de datos';

  @override
  String get dataImport => 'Importar copia (JSON o CSV)';

  @override
  String get dataExport => 'Exportar copia (JSON)';

  @override
  String get msgImported => 'Datos importados correctamente';

  @override
  String get msgExported => 'Datos exportados correctamente';

  @override
  String get msgCleared => 'Todos los datos se han borrado';

  @override
  String get msgImportError => 'Los datos no se pudieron importar';

  @override
  String get msgExportError => 'Los datos no se pudieron exportar';

  @override
  String get msgClearError => 'Los datos no se pudieron borrar';

  @override
  String get dataTitle => 'Gestión de datos';

  @override
  String get dataExportDesc =>
      'Guarda todo el historial como archivo JSON con versión';

  @override
  String get dataImportDesc =>
      'Restaura desde una copia JSON; también sirven los CSV de versiones anteriores';

  @override
  String get dataClearAll => 'Borrar todos los datos';

  @override
  String get dataClearConfirm => 'Borrar datos';

  @override
  String get dataClearDesc =>
      'Borra permanentemente todos los lavados del dispositivo';

  @override
  String get dataClearTitle => '¿Borrar todos los datos?';

  @override
  String get dataClearMsg =>
      'Esta acción borrará permanentemente todos los lavados registrados. No se puede deshacer.';

  @override
  String get dlgDelete => 'Eliminar';

  @override
  String get dlgCancel => 'Cancelar';

  @override
  String get setAppearance => 'Apariencia';

  @override
  String get setAccent => 'Color de acento';

  @override
  String get setAccentSystem => 'Sistema';

  @override
  String get setAccentSystemDesc =>
      'Sigue tu fondo de pantalla en Android 12+. Si no, usa el preset elegido.';

  @override
  String get presetVerdigris => 'Verdigrís';

  @override
  String get presetMocha => 'Moka';

  @override
  String get presetBlossom => 'Floración';

  @override
  String get presetMidnight => 'Medianoche';

  @override
  String get presetDawn => 'Amanecer';

  @override
  String get presetTwilight => 'Crepúsculo';

  @override
  String get presetForest => 'Bosque';

  @override
  String get presetSunset => 'Atardecer';

  @override
  String get presetArctic => 'Ártico';

  @override
  String get presetWarmCoral => 'Coral cálido';

  @override
  String get presetLavender => 'Lavanda';

  @override
  String get presetSage => 'Salvia';

  @override
  String get presetOcean => 'Océano';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeAuto => 'Auto';

  @override
  String get setLanguage => 'Idioma';

  @override
  String get setLanguageDesc => 'Idioma de la interfaz, o seguir el sistema.';

  @override
  String get setLangAuto => 'Automático (Sistema)';

  @override
  String get setReminders => 'Recordatorios';

  @override
  String get setReminderWashDay => 'Avisarme el día de lavado';

  @override
  String get setReminderDesc =>
      'Una sola notificación el día de lavado previsto.';

  @override
  String get setReminderTime => 'Hora del aviso';

  @override
  String get aboutSection => 'Acerca de';

  @override
  String get aboutTitle => 'Acerca de · Licencias';

  @override
  String get aboutOrigin =>
      'Hair Wash Tracker es una app original de Miguel Ángel Rodríguez Dalí (marodriguezd). Es software libre: puedes redistribuirlo y/o modificarlo bajo los términos de la Licencia Pública General GNU v3.0, cuyo texto completo se incluye en esta sección. La tipografía Syne incluida tiene su propia licencia, la SIL Open Font License 1.1.';

  @override
  String get aboutAppLicense => 'Licencia de la app (GPL-3.0)';

  @override
  String get aboutFontsTitle => 'Tipografías incluidas';

  @override
  String get aboutThirdParty => 'Licencias de terceros';

  @override
  String get aboutThirdPartyDesc =>
      'Licencias de los paquetes y componentes incluidos en la app';

  @override
  String get aboutLoadError => 'No se pudo cargar el texto de la licencia.';

  @override
  String get notifWashDayBody => 'Hoy es tu día de lavado previsto';

  @override
  String get dayNote => 'Nota';

  @override
  String get dayNoteHint => 'Nota opcional para este lavado';

  @override
  String get dayProducts => 'Productos usados';

  @override
  String get dayProductsHint =>
      'Separados por comas, p. ej. Champú, Mascarilla';

  @override
  String get dayKind => 'Tipo de lavado';

  @override
  String get washKindSimple => 'Simple';

  @override
  String get washKindMask => 'Mascarilla';

  @override
  String get washKindTreatment => 'Tratamiento';

  @override
  String get daySave => 'Guardar';

  @override
  String get dayMarkWash => 'Marcar como lavado';

  @override
  String get dayRemoveWash => 'Quitar lavado';

  @override
  String get dayRemoveWashMsg =>
      'Se quitará el lavado de este día junto con su tipo, su nota y sus productos.';

  @override
  String get widgetLastWash => 'Último lavado';

  @override
  String get widgetNextWash => 'Próximo lavado';

  @override
  String get widgetWashToday => 'Lavar hoy';

  @override
  String get widgetWashedToday => 'Lavado hoy';

  @override
  String get widgetYesterday => 'Ayer';

  @override
  String widgetDaysAgo(int days) {
    return 'Hace $days días';
  }

  @override
  String widgetInDays(int days) {
    return 'En $days días';
  }

  @override
  String get widgetNoWashes => 'Aún no hay lavados';

  @override
  String get statsNextWash => 'Próximo lavado recomendado';

  @override
  String get statsKeepLogging => 'Sigue registrando lavados';

  @override
  String get statsDueToday => 'Hoy';

  @override
  String get statsDueTomorrow => 'Mañana';

  @override
  String statsDueInDays(int days) {
    return 'En $days días';
  }

  @override
  String get confLow => 'Confianza baja';

  @override
  String get confMedium => 'Confianza media';

  @override
  String get confHigh => 'Confianza alta';

  @override
  String get statsCalcDesc =>
      'Calculado con tu modelo de rutina EWMA y tu ritmo reciente';

  @override
  String get statsCadence => 'Ritmo de rutina';

  @override
  String get statsInterval => 'Intervalo';

  @override
  String get statsEwma => 'Cadencia EWMA';

  @override
  String get statsTrend => 'Tendencia';

  @override
  String get statsRecentPace => 'Ritmo reciente';

  @override
  String get statsAverage => 'Media';

  @override
  String get statsMedian => 'Mediana';

  @override
  String get trendUp => 'En aumento';

  @override
  String get trendDown => 'En descenso';

  @override
  String get trendFlat => 'Estable';

  @override
  String get statsVolume => 'Resumen de volumen';

  @override
  String get statsAllTime => 'Total';

  @override
  String get statsThisWeek => 'Esta semana';

  @override
  String get statsThisMonth => 'Este mes';

  @override
  String get statsTreatedSection => 'Mascarillas y tratamientos';

  @override
  String get statsTreatedTotal => 'Con tratamiento';

  @override
  String get statsTreatedInterval => 'Intervalo medio';

  @override
  String get statsTreatedLast => 'Última';

  @override
  String get statsTreatedToday => 'Hoy';

  @override
  String get statsTreatedYesterday => 'Ayer';

  @override
  String statsTreatedDaysAgo(int days) {
    return 'Hace $days días';
  }

  @override
  String get statsCurrentStreak => 'Racha actual';

  @override
  String get statsBestStreak => 'Mejor racha';

  @override
  String get statsStreakUnit => 'lavados';

  @override
  String get statsIntervalChart => 'Historial de intervalos';

  @override
  String get statsIntervalsSummary => 'Intervalos entre lavados en días';

  @override
  String get monthTitle => 'Lavados este mes';

  @override
  String get emptyNoWashes => 'Aún sin lavados';

  @override
  String get emptyNoWashesMsg =>
      'Empieza a registrar tus lavados para ver tu progreso aquí.';

  @override
  String get emptyAddFirst => 'Añadir primer lavado';
}
