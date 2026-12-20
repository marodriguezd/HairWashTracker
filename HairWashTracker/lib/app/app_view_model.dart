import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/repositories/preferences_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/language_preference.dart';
import '../models/theme_preference.dart';

/// ViewModel for the app shell: the theme and language state the
/// MaterialApp root consumes, persisted through [PreferencesRepository].
///
/// This state used to live inside the old single controller alongside
/// the wash history; it moved out in the MVVM migration (plan piece
/// P3) so the shell has its own owner. The ViewModel deliberately holds
/// no platform services: republishing the surfaces whose text follows
/// the language (the scheduled reminder, the home widget, the launcher
/// shortcut) stays with the home feature's ViewModel, which listens to
/// this ViewModel and reacts when the effective language changes.
class AppViewModel extends ChangeNotifier {
  final PreferencesRepository _preferences;
  final Completer<void> _ready = Completer<void>();
  bool _disposed = false;

  AppThemeMode _themeMode = AppThemeMode.system;
  AppPresetTheme _themePreset = AppPresetTheme.verdigris;
  bool _useDynamicColor = false;
  String _languageCode = LanguagePreference.auto;

  AppViewModel({PreferencesRepository? preferencesRepository})
    : _preferences = preferencesRepository ?? PreferencesRepository() {
    _load();
  }

  /// Settles when the initial preference load has finished, successfully
  /// or not. The home ViewModel awaits it before its startup republish
  /// so the reminder, widget and shortcut are composed in the loaded
  /// language — the same ordering the old single combined load
  /// guaranteed.
  Future<void> get ready => _ready.future;

  AppThemeMode get themeMode => _themeMode;
  AppPresetTheme get themePreset => _themePreset;
  bool get useDynamicColor => _useDynamicColor;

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

  /// Loads the persisted shell state concurrently and publishes it in a
  /// single notification, avoiding a rebuild per field at startup.
  Future<void> _load() async {
    try {
      final results = await Future.wait<Object?>([
        _preferences.getThemeMode(),
        _preferences.getThemePreset(),
        _preferences.getUseDynamicColor(),
        _preferences.getLanguageCode(),
      ]);
      if (_disposed) return;
      _themeMode = results[0] as AppThemeMode;
      _themePreset = results[1] as AppPresetTheme;
      _useDynamicColor = results[2] as bool;
      _languageCode = _normalizeLanguage(results[3] as String);
      notifyListeners();
    } catch (e) {
      // The repository resolves a failed read to its documented default,
      // so reaching here means something unexpected; the in-memory
      // defaults above are the same defaults, and the shell must still
      // come up.
      debugPrint('Error loading shell preferences: $e');
    } finally {
      if (!_ready.isCompleted) _ready.complete();
    }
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

  Future<void> setLanguageCode(String code) async {
    _languageCode = _normalizeLanguage(code);
    await _guarded(
      () => _preferences.setLanguageCode(_languageCode),
      'Error saving language',
    );
    // Listeners (the home ViewModel) republish the reminder, the widget
    // and the shortcut title in the new language; see the class doc for
    // why that reaction does not live here.
    if (!_disposed) notifyListeners();
  }

  static String _normalizeLanguage(String code) {
    final trimmed = code.trim();
    final supported =
        trimmed == LanguagePreference.auto ||
        AppLocalizations.isSupported(trimmed);
    return supported ? trimmed : 'en';
  }

  /// Runs a best-effort side effect — a preference write — logging a
  /// failure instead of propagating it: the in-memory state has already
  /// moved on, and a storage error must not break the interaction that
  /// triggered the effect. [errorLabel] is the log line's prefix, kept
  /// specific per call site (audit finding C4).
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
