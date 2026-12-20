import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';

import '../models/wash_event.dart';
import '../models/theme_preference.dart';
import '../models/language_preference.dart';
import '../models/reminder_preference.dart';
import '../l10n/app_localizations.dart';
import '../data/repositories/preferences_repository.dart';
import '../data/repositories/wash_repository.dart';
import '../data/services/file_operations_service.dart';
import '../data/services/reminder_service.dart';
import '../data/services/shortcut_service.dart';
import '../data/services/widget_sync_service.dart';
import '../utils/haptics.dart';
import '../utils/statistics_calculator.dart';
import '../utils/wash_predictive_model.dart';
import '../models/prediction_result.dart';

/// Resolves the user's picked backup file, or `null` when the picker was
/// dismissed. Injectable so the cancelled-import path stays testable without
/// driving the native picker.
typedef FilePickerCallback = Future<String?> Function();

class AppController extends ChangeNotifier {
  final WashRepository _repository;
  final PreferencesRepository _preferences;
  final IFileOperations _fileOperations;
  final IReminderService? _reminders;
  final IWidgetSyncService? _widgetSync;
  final IShortcutService? _shortcuts;
  final FilePickerCallback? _pickFile;
  bool _initialized = false;
  bool _pendingWashTodayShortcut = false;

  /// Set once any wash-today activation has reached the handler this
  /// session. The end-of-load launch-action recovery consults it so the
  /// launch that launched the app can never toggle today twice.
  bool _shortcutActionHandled = false;

  /// Set when the initial load has failed for good: [_initialized] then
  /// stays false all session, and shortcut taps must be dropped rather
  /// than queued into a queue that can never drain (audit finding A9).
  bool _initialLoadFailed = false;

  List<WashEvent> _selectedEvents = [];
  DateTime _focusedDay = DateTime.now();
  AppThemeMode _themeMode = AppThemeMode.system;
  AppPresetTheme _themePreset = AppPresetTheme.verdigris;
  String _languageCode = LanguagePreference.auto;
  bool _useDynamicColor = false;
  bool _remindersEnabled = false;
  int _reminderTimeMinutes = ReminderPreference.defaultTimeMinutes;
  bool _disposed = false;

  // The calendar renders ~42 cells per frame and the stats page reads the
  // prediction through several getters. Both are pure functions of the event
  // list, so they are cached and invalidated only when that list changes.
  PredictionResult? _prediction;
  Set<int>? _washDayKeys;
  Set<int>? _predictedDayKeys;
  List<DateTime>? _predictedDates;

  AppController({
    required this._repository,
    required this._fileOperations,
    PreferencesRepository? preferencesRepository,
    IReminderService? reminderService,
    IWidgetSyncService? widgetSyncService,
    IShortcutService? shortcutService,
    this._pickFile,
  }) : _preferences = preferencesRepository ?? PreferencesRepository(),
       _reminders = reminderService,
       _widgetSync = widgetSyncService,
       _shortcuts = shortcutService {
    _registerShortcutHandler();
    _initialize();
  }

  /// Runs a best-effort side effect — a preference write, a platform
  /// sync — logging a failure instead of propagating it: the in-memory
  /// state has already moved on, and a storage or platform error must
  /// not break the interaction that triggered the effect. [errorLabel]
  /// is the log line's prefix, kept specific per call site (audit
  /// finding C4).
  Future<void> _guarded(
    Future<void> Function() action,
    String errorLabel,
  ) async {
    try {
      await action();
    } catch (e) {
      debugPrint('$errorLabel: $e');
    }
  }

  List<WashEvent> get selectedEvents => List.unmodifiable(_selectedEvents);
  DateTime get focusedDay => _focusedDay;
  AppThemeMode get themeMode => _themeMode;
  AppPresetTheme get themePreset => _themePreset;

  /// Stored language value: `'auto'` or a supported language code.
  String get languageCode => _languageCode;

  /// Effective UI language code after resolving `'auto'` from the OS locale.
  String get effectiveLanguageCode {
    if (_languageCode != LanguagePreference.auto) return _languageCode;
    try {
      final locale = WidgetsBinding.instance.platformDispatcher.locale;
      return AppLocalizations.systemDefaultCode(
        locale.languageCode,
        locale.scriptCode,
        locale.countryCode,
      );
    } catch (e) {
      return 'en';
    }
  }

  Locale get flutterLocale => Locale(effectiveLanguageCode);

  /// Localized string lookup for the effective UI language.
  String tr(String key) =>
      AppLocalizations.stringFor(effectiveLanguageCode, key);

  Future<void> setLanguageCode(String code) async {
    _languageCode = _normalizeLanguage(code);
    await _guarded(
      () => _preferences.setLanguageCode(_languageCode),
      'Error saving language',
    );
    if (_disposed) return;
    // Three surfaces carry text composed in the language in effect when
    // they were published — the scheduled reminder, the home widget and
    // the launcher shortcut — and none of them follows an in-app
    // language change on its own; without this republish they keep the
    // old language until the next launch (audit finding A5). Same trio,
    // same order as the startup load.
    await _syncReminder();
    await _syncWidget();
    _publishShortcutTitle();
    // The awaits opened a window in which the controller may have been
    // disposed; notifying then would throw.
    if (!_disposed) notifyListeners();
  }

  bool get useDynamicColor => _useDynamicColor;

  bool get remindersEnabled => _remindersEnabled;

  /// Chosen reminder time of day; the persisted form is minutes after
  /// midnight (see [ReminderPreference]).
  TimeOfDay get reminderTime => TimeOfDay(
    hour: _reminderTimeMinutes ~/ 60,
    minute: _reminderTimeMinutes % 60,
  );

  int get totalWashes => StatisticsCalculator.getTotalWashes(_selectedEvents);
  int get currentWeekWashes =>
      StatisticsCalculator.getWashesForWeek(_selectedEvents, DateTime.now());
  int get currentMonthWashes =>
      StatisticsCalculator.getWashesForMonth(_selectedEvents, _focusedDay);
  double get averageInterval =>
      StatisticsCalculator.getAverageIntervalDays(_selectedEvents);
  double get medianInterval =>
      StatisticsCalculator.getMedianIntervalDays(_selectedEvents);
  ({int current, int best}) get washStreaks =>
      StatisticsCalculator.getStreaks(_selectedEvents);
  List<int> get intervalHistory =>
      StatisticsCalculator.getIntervalsDays(_selectedEvents);

  PredictionResult get prediction =>
      _prediction ??= WashPredictiveModel.predict(_selectedEvents);

  DateTime? get nextRecommendedWashDate =>
      _selectedEvents.isEmpty ? null : prediction.nextWashDate;

  /// Defensive unmodifiable copy: the underlying list belongs to the cached
  /// [PredictionResult] and mutating it would corrupt every later read.
  List<DateTime> get predictedWashDates =>
      _predictedDates ??= List.unmodifiable(prediction.predictedDates);
  PredictionConfidence get predictionConfidence => prediction.confidence;
  double get adaptiveInterval => prediction.adaptiveIntervalDays;
  double get trendSlope => prediction.trendSlope;
  int? get preferredWeekday => prediction.preferredWeekday;

  Set<int> get _washDays =>
      _washDayKeys ??= _selectedEvents.map((event) => event.dayKey).toSet();

  Set<int> get _predictedDays =>
      _predictedDayKeys ??= prediction.predictedDates.map(dayKeyOf).toSet();

  List<WashEvent> getEventsForDay(DateTime day) {
    final key = dayKeyOf(day);
    if (!_washDays.contains(key)) return const [];
    return List.unmodifiable(
      _selectedEvents.where((event) => event.dayKey == key),
    );
  }

  bool isWashDay(DateTime day) => _washDays.contains(dayKeyOf(day));

  /// Whether the wash on [day] carries a note or products. The calendar
  /// reads this per cell, so it goes through the day-key set first and only
  /// touches the event list for actual wash days.
  bool hasWashDetails(DateTime day) {
    if (!_washDays.contains(dayKeyOf(day))) return false;
    return getEventsForDay(day).first.hasDetails;
  }

  /// Replaces the note and products of an existing wash day.
  ///
  /// Details never create a wash: creation stays with [toggleWashDay], so a
  /// stray editor save cannot log a day the user never marked. Future days
  /// are ignored for the same reason toggling them is.
  void setWashDetails(
    DateTime day, {
    String? note,
    List<String> products = const [],
  }) {
    if (dayKeyOf(day) > dayKeyOf(DateTime.now())) return;
    final key = dayKeyOf(day);
    final index = _selectedEvents.indexWhere((event) => event.dayKey == key);
    if (index < 0) return;
    _selectedEvents[index] = WashEvent.create(
      date: _selectedEvents[index].date,
      note: note,
      products: products,
    );
    // Derived caches key on dates only, and the date did not change, so the
    // prediction and day sets stay valid; only persistence and listeners
    // need to know.
    _saveEvents();
    notifyListeners();
  }

  bool isPredictedWashDay(DateTime day) =>
      _predictedDays.contains(dayKeyOf(day));

  void toggleWashDay(DateTime day) {
    // A wash cannot be logged before it happens. The calendar can navigate
    // years into the future, and a future entry would anchor the prediction
    // and the counters to a day that has not occurred yet.
    if (dayKeyOf(day) > dayKeyOf(DateTime.now())) return;
    final key = dayKeyOf(day);
    if (_washDays.contains(key)) {
      _selectedEvents.removeWhere((event) => event.dayKey == key);
    } else {
      _selectedEvents.add(WashEvent.create(date: day));
    }
    _invalidateDerived();
    _saveEvents();
    _syncReminder();
    _syncWidget();
    notifyListeners();
  }

  /// Keeps the focused day in the same local-noon frame as every stored event:
  /// the calendar's page callback hands back UTC instants, which would leak a
  /// midnight instant into month counts and later date arithmetic.
  void setFocusedDay(DateTime day) {
    _focusedDay = DateTime(day.year, day.month, day.day, 12);
    notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode = mode;
    await _guarded(
      () => _preferences.setThemeMode(mode),
      'Error saving theme mode',
    );
    if (!_disposed) notifyListeners();
  }

  Future<void> setThemePreset(AppPresetTheme preset) async {
    _themePreset = preset;
    // Picking a seed accent opts out of system dynamic color.
    if (_useDynamicColor) {
      _useDynamicColor = false;
      await _guarded(
        () => _preferences.setUseDynamicColor(false),
        'Error disabling dynamic color for the new preset',
      );
    }
    await _guarded(
      () => _preferences.setThemePreset(preset),
      'Error saving theme preset',
    );
    if (!_disposed) notifyListeners();
  }

  Future<void> setUseDynamicColor(bool value) async {
    _useDynamicColor = value;
    await _guarded(
      () => _preferences.setUseDynamicColor(value),
      'Error saving dynamic color',
    );
    if (!_disposed) notifyListeners();
  }

  void previousMonth() => _shiftFocusedMonth(-1);

  void nextMonth() => _shiftFocusedMonth(1);

  /// Shifts the focused month while clamping the day to the target month's
  /// length, so Jan 31 → Feb 28 instead of overflowing into March.
  void _shiftFocusedMonth(int delta) {
    final firstOfTarget = DateTime(
      _focusedDay.year,
      _focusedDay.month + delta,
      1,
    );
    final daysInTarget = DateTime(
      firstOfTarget.year,
      firstOfTarget.month + 1,
      0,
    ).day;
    final day = _focusedDay.day > daysInTarget ? daysInTarget : _focusedDay.day;
    _focusedDay = DateTime(firstOfTarget.year, firstOfTarget.month, day, 12);
    notifyListeners();
  }

  /// Loads events and preferences concurrently and publishes them in a single
  /// notification, avoiding a rebuild per persisted field at startup.
  Future<void> _initialize() async {
    try {
      final results = await Future.wait<Object?>([
        _repository.loadWashEvents(),
        _preferences.getThemeMode(),
        _preferences.getThemePreset(),
        _preferences.getUseDynamicColor(),
        _preferences.getLanguageCode(),
        _preferences.getReminderEnabled(),
        _preferences.getReminderTimeMinutes(),
      ]);
      if (_disposed) return;
      _setEvents(results[0] as List<WashEvent>);
      _themeMode = results[1] as AppThemeMode;
      _themePreset = results[2] as AppPresetTheme;
      _useDynamicColor = results[3] as bool;
      _languageCode = _normalizeLanguage(results[4] as String);
      _remindersEnabled = results[5] as bool;
      _reminderTimeMinutes = results[6] as int;
      notifyListeners();
      _initialized = true;
      // The scheduled reminder (if any) was computed before this launch, so
      // re-derive it from the state just loaded: prediction, time and
      // language may all have moved since it was programmed. This runs
      // after the state is published so a slow or failing notification
      // plugin can never hold up the first frame.
      await _syncReminder();
      // Same reasoning for the home-screen widget: its texts were composed
      // before this launch (or by the background callback), so republish
      // them from the state just loaded.
      await _syncWidget();
      // The shortcut item is published only now: its title follows the
      // in-app language, which was not known before this load.
      _publishShortcutTitle();
      // A cold start from the shortcut delivers its action while this load
      // is still running; it was queued rather than applied to the empty
      // pre-load state, and lands now that the real state is in place.
      if (_pendingWashTodayShortcut) {
        _pendingWashTodayShortcut = false;
        _applyWashTodayShortcut();
      }
      // The startup delivery can still have missed the launch action
      // entirely (see IShortcutService.recoverLaunchAction); ask for it
      // now that the real state is in place and can take the toggle.
      _recoverLaunchAction();
    } catch (e) {
      debugPrint('Error loading persisted state: $e');
      _initialLoadFailed = true;
      if (_pendingWashTodayShortcut) {
        _pendingWashTodayShortcut = false;
        debugPrint(
          'Dropping the queued wash-today shortcut: the initial load failed',
        );
      }
    }
  }

  /// Re-derives the single scheduled reminder from the current state.
  ///
  /// Called after every change that feeds it — events, the reminder
  /// preference — so the notification can never point at a stale prediction.
  /// The notification text is localized here, at programming time, in the
  /// language currently in effect.
  /// Re-reads the stored events and republishes them, re-deriving the
  /// reminder and the widget from the fresh list.
  ///
  /// The home widget's background callback writes through its own
  /// repository instance while the app is backgrounded; without this
  /// reload the in-memory list stays stale and the next in-app save
  /// silently overwrites the widget's toggle (audit finding A3). The
  /// home page calls this when the app returns to the foreground.
  Future<void> refreshEventsFromStorage() async {
    if (!_initialized || _disposed) return;
    try {
      final stored = await _repository.loadWashEvents();
      if (_disposed) return;
      _setEvents(stored);
      notifyListeners();
      await _syncReminder();
      await _syncWidget();
    } catch (e) {
      debugPrint('Error refreshing events: $e');
    }
  }

  Future<void> _syncReminder() async {
    final service = _reminders;
    if (service == null) return;
    await _guarded(
      () => service.syncReminder(
        enabled: _remindersEnabled,
        timeMinutes: _reminderTimeMinutes,
        nextWashDate: nextRecommendedWashDate,
        title: tr('appTitle'),
        body: tr('notifWashDayBody'),
        channelName: tr('setReminders'),
      ),
      'Error syncing wash reminder',
    );
  }

  /// Republishes the home-screen widget data from the current state.
  ///
  /// Called at the same points as [_syncReminder] — startup load, wash
  /// toggle, import, clear-all — so the widget can never show a prediction
  /// derived from events that no longer exist. Editing a wash's details
  /// skips it on purpose: details do not feed any widget text.
  Future<void> _syncWidget() async {
    final service = _widgetSync;
    if (service == null) return;
    await _guarded(
      () => service.syncWidget(events: _selectedEvents, tr: tr),
      'Error syncing home widget',
    );
  }

  /// Routes launcher shortcut activations into [_onShortcutAction].
  ///
  /// Registered from the constructor, before the initial load: on a cold
  /// start from the shortcut the platform delivers the action as soon as
  /// the handler exists, and dropping it because the state has not loaded
  /// yet would lose the user's tap entirely.
  void _registerShortcutHandler() {
    final service = _shortcuts;
    if (service == null) return;
    try {
      service.initialize(_onShortcutAction);
    } catch (e) {
      debugPrint('Error registering launcher shortcut: $e');
    }
  }

  void _publishShortcutTitle() {
    final service = _shortcuts;
    if (service == null) return;
    try {
      service.setWashTodayTitle(tr('widgetWashToday'));
    } catch (e) {
      debugPrint('Error publishing launcher shortcut: $e');
    }
  }

  /// Asks the platform to repeat its launch-action read, once, at the end
  /// of a successful initial load. Skipped when an activation already
  /// reached the handler this session: that launch was delivered, and
  /// asking again must not toggle today a second time.
  void _recoverLaunchAction() {
    final service = _shortcuts;
    if (service == null || _shortcutActionHandled) return;
    try {
      service.recoverLaunchAction();
    } catch (e) {
      debugPrint('Error recovering the launch shortcut action: $e');
    }
  }

  void _onShortcutAction(String type) {
    if (_disposed) return;
    if (type != IShortcutService.washTodayType) return;
    _shortcutActionHandled = true;
    if (_pendingWashTodayShortcut) {
      // The platform can deliver the same cold-start launch twice (see
      // IShortcutService.initialize); the tap is already queued and lands
      // once when the load completes, so the repeat must not apply on its
      // own — two toggles would cancel each other and the wash would be
      // lost, which is exactly what 1.2.0 and 1.2.1 did on hardware.
      return;
    }
    if (!_initialized) {
      if (_initialLoadFailed) {
        debugPrint('Dropping a wash-today shortcut: the initial load failed');
        return;
      }
      _pendingWashTodayShortcut = true;
      return;
    }
    _applyWashTodayShortcut();
  }

  /// The shortcut performs the calendar's own toggle, with the calendar's
  /// own feedback: the selection haptic that accompanies a day tap.
  void _applyWashTodayShortcut() {
    Haptics.selectionHaptic();
    toggleWashDay(DateTime.now());
  }

  Future<void> setRemindersEnabled(bool value) async {
    // The platform permission is requested here and nowhere else: turning
    // the switch on is the only moment the user has asked to be notified,
    // so it is the only moment the app may ask.
    if (value) {
      await _guarded(
        () async => _reminders?.requestPermission(),
        'Error requesting notification permission',
      );
    }
    _remindersEnabled = value;
    await _guarded(
      () => _preferences.setReminderEnabled(value),
      'Error saving reminder preference',
    );
    await _syncReminder();
    if (!_disposed) notifyListeners();
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    _reminderTimeMinutes = time.hour * 60 + time.minute;
    await _guarded(
      () => _preferences.setReminderTimeMinutes(_reminderTimeMinutes),
      'Error saving reminder time',
    );
    await _syncReminder();
    if (!_disposed) notifyListeners();
  }

  static String _normalizeLanguage(String code) {
    final trimmed = code.trim();
    final supported =
        trimmed == LanguagePreference.auto ||
        AppLocalizations.isSupported(trimmed);
    return supported ? trimmed : 'en';
  }

  /// Replaces the event list while preserving the one-event-per-day invariant;
  /// imported or restored duplicates would otherwise double-count statistics.
  void _setEvents(Iterable<WashEvent> events) {
    final seen = <int>{};
    _selectedEvents = [
      for (final event in events)
        if (seen.add(event.dayKey)) event,
    ];
    _invalidateDerived();
  }

  void _invalidateDerived() {
    _prediction = null;
    _washDayKeys = null;
    _predictedDayKeys = null;
    _predictedDates = null;
  }

  Future<void> _saveEvents() async {
    await _guarded(
      () => _repository.saveWashEvents(_selectedEvents),
      'Error saving events',
    );
  }

  /// Writes the versioned JSON backup and hands it to the share sheet.
  ///
  /// The caller renders any failure, so it is not wrapped again here.
  Future<void> exportData() async {
    final content = await _fileOperations.exportToJson(_selectedEvents);
    final filename =
        'hair_wash_tracker_backup_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.json';
    await _fileOperations.shareFile(content, filename);
  }

  /// Restores a backup and returns `false` when the picker was dismissed, so
  /// callers can avoid reporting a successful import that never happened.
  ///
  /// Every file type is selectable on purpose. Android providers report CSV as
  /// `text/csv`, `text/comma-separated-values` or plain `text/plain` depending
  /// on how the file arrived, so an extension filter would hide a 1.0.x backup
  /// from the very users who need it; the content sniffing in the service is
  /// what actually decides whether a file is a backup.
  Future<bool> importData() async {
    if (_disposed) return false;
    final path = await _pickBackupFile();
    if (path == null || _disposed) return false;

    final events = await _fileOperations.importFromBackup(path);
    if (_disposed) return false;
    // A backup can carry future dates (a mis-set clock, a hand edit);
    // toggleWashDay refuses them interactively, and an import must not
    // smuggle in what the calendar forbids — a future entry would
    // anchor the prediction ahead of today (audit finding A4). The
    // filter runs before the empty check, so an all-future backup is
    // rejected like any other backup with no usable dates.
    final todayKey = dayKeyOf(DateTime.now());
    final usable = [
      for (final event in events)
        if (event.dayKey <= todayKey) event,
    ];
    _rejectEmptyImport(usable);
    _setEvents(usable);
    await _saveEvents();
    await _syncReminder();
    await _syncWidget();
    if (_disposed) return false;
    notifyListeners();
    return true;
  }

  /// A backup with no usable dates is a failed restore, not an instruction to
  /// erase the current history.
  static void _rejectEmptyImport(List<WashEvent> events) {
    if (events.isEmpty) {
      throw const FormatException('No wash dates found in the selected file');
    }
  }

  Future<String?> _pickBackupFile() async {
    final picker = _pickFile;
    if (picker != null) return picker();
    final file = await FilePicker.pickFile(type: FileType.any);
    return file?.path;
  }

  /// Wipes the store before the in-memory list: if the wipe fails the user keeps
  /// a calendar that still matches the data on disk instead of an empty shell.
  Future<void> clearAllData() async {
    await _repository.clearWashEvents();
    _setEvents(const []);
    // With no history there is no prediction: the sync cancels the
    // scheduled reminder instead of leaving it pointing at erased data,
    // and the widget sync drops the erased dates it was still showing.
    await _syncReminder();
    await _syncWidget();
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
