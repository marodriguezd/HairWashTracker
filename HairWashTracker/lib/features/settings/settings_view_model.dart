import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_view_model.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/wash_repository.dart';
import '../../data/services/file_operations_service.dart';
import '../../data/services/reminder_service.dart';
import '../../domain/models/reminder_preference.dart';
import '../../domain/models/theme_preference.dart';
import '../../domain/models/wash_event.dart';

/// Resolves the user's picked backup file, or `null` when the picker was
/// dismissed. Injectable so the cancelled-import path stays testable without
/// driving the native picker.
typedef FilePickerCallback = Future<String?> Function();

/// ViewModel for the settings feature: reminder settings and data
/// management, plus the settings page's actions on the app shell.
///
/// Theme and language state itself lives in [AppViewModel]; this
/// ViewModel only forwards the page's changes to it. Reminder settings
/// are owned here and persisted through [PreferencesRepository]; the
/// schedule derived from them is not — it belongs to the home feature
/// (its HomeViewModel), which re-derives it from the persisted values
/// whenever [onReminderSettingsChanged] fires. Data management writes
/// through [WashRepository], the source of truth for the history, and
/// then asks the history owner to reload through [onHistoryChanged], so
/// no second in-memory copy of the events ever exists.
class SettingsViewModel extends ChangeNotifier {
  final WashRepository _repository;
  final IFileOperations _fileOperations;
  final AppViewModel _appViewModel;
  final PreferencesRepository _preferences;
  final IReminderService? _reminderService;
  final FilePickerCallback? _pickFile;
  final Future<void> Function()? _onHistoryChanged;
  final Future<void> Function()? _onReminderSettingsChanged;

  bool _remindersEnabled = false;
  int _reminderTimeMinutes = ReminderPreference.defaultTimeMinutes;
  bool _disposed = false;

  SettingsViewModel({
    required this._repository,
    required this._fileOperations,
    required this._appViewModel,
    PreferencesRepository? preferencesRepository,
    this._reminderService,
    this._pickFile,
    this._onHistoryChanged,
    this._onReminderSettingsChanged,
  }) : _preferences = preferencesRepository ?? PreferencesRepository() {
    _loadReminderSettings();
  }

  bool get remindersEnabled => _remindersEnabled;

  /// Chosen reminder time of day; the persisted form is minutes after
  /// midnight (see [ReminderPreference]).
  TimeOfDay get reminderTime => TimeOfDay(
    hour: _reminderTimeMinutes ~/ 60,
    minute: _reminderTimeMinutes % 60,
  );

  Future<void> _loadReminderSettings() async {
    try {
      final results = await Future.wait<Object?>([
        _preferences.getReminderEnabled(),
        _preferences.getReminderTimeMinutes(),
      ]);
      if (_disposed) return;
      _remindersEnabled = results[0] as bool;
      _reminderTimeMinutes = results[1] as int;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading reminder settings: $e');
    }
  }

  Future<void> setLanguageCode(String code) =>
      _appViewModel.setLanguageCode(code);

  Future<void> setThemePreset(AppPresetTheme preset) =>
      _appViewModel.setThemePreset(preset);

  Future<void> setUseDynamicColor(bool value) =>
      _appViewModel.setUseDynamicColor(value);

  Future<void> setRemindersEnabled(bool value) async {
    // The platform permission is requested here and nowhere else: turning
    // the switch on is the only moment the user has asked to be notified,
    // so it is the only moment the app may ask.
    if (value) {
      await _guarded(
        () async => _reminderService?.requestPermission(),
        'Error requesting notification permission',
      );
    }
    _remindersEnabled = value;
    await _guarded(
      () => _preferences.setReminderEnabled(value),
      'Error saving reminder preference',
    );
    await _onReminderSettingsChanged?.call();
    if (!_disposed) notifyListeners();
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    _reminderTimeMinutes = time.hour * 60 + time.minute;
    await _guarded(
      () => _preferences.setReminderTimeMinutes(_reminderTimeMinutes),
      'Error saving reminder time',
    );
    await _onReminderSettingsChanged?.call();
    if (!_disposed) notifyListeners();
  }

  /// Writes the versioned JSON backup of the stored history and hands it
  /// to the share sheet.
  ///
  /// The caller renders any failure, so it is not wrapped again here.
  Future<void> exportData() async {
    final events = await _repository.loadWashEvents();
    final content = await _fileOperations.exportToJson(events);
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
    await _guarded(
      () => _repository.saveWashEvents(usable),
      'Error saving events',
    );
    // The store is the source of truth: the history owner reloads from
    // it, which also re-derives the reminder and the widget from the
    // restored list.
    await _onHistoryChanged?.call();
    if (_disposed) return false;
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

  /// Wipes the store before anything else: if the wipe fails the user keeps
  /// a calendar that still matches the data on disk instead of an empty shell.
  Future<void> clearAllData() async {
    await _repository.clearWashEvents();
    // With no history there is no prediction: the reload makes the
    // history owner cancel the scheduled reminder instead of leaving it
    // pointing at erased data, and drop the erased dates from the widget.
    await _onHistoryChanged?.call();
  }

  /// Runs a best-effort side effect — a preference write, a permission
  /// request — logging a failure instead of propagating it: the
  /// in-memory state has already moved on, and a storage or platform
  /// error must not break the interaction that triggered the effect.
  /// [errorLabel] is the log line's prefix, kept specific per call site
  /// (audit finding C4).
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

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
