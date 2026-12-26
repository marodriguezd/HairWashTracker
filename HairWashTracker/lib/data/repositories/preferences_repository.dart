import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/language_preference.dart';
import '../../domain/models/reminder_preference.dart';
import '../../domain/models/theme_preference.dart';

/// Owns every persisted user preference: theme, language and reminder
/// settings, each over its long-standing SharedPreferences key.
///
/// Keys, defaults and fallbacks are exactly the ones the preference
/// holders in `models/` used before this repository existed — installed
/// apps carry values under these keys, so renaming one would silently
/// reset that preference on upgrade. Reads never throw: a store that
/// fails to answer resolves to the documented default instead of
/// breaking the interaction that asked.
class PreferencesRepository {
  static const String _themeModeKey = 'theme_mode';
  static const String _themePresetKey = 'theme_preset';
  static const String _dynamicColorKey = 'use_dynamic_color';
  static const String _languageKey = 'app_language';
  static const String _reminderEnabledKey = 'reminder_enabled';
  static const String _reminderTimeKey = 'reminder_time_minutes';

  /// The one read template behind every getter: fetch the store, let
  /// [read] extract and validate the stored value, and resolve to
  /// [fallback] when the store cannot answer, logging the failure
  /// under [label]. Each getter keeps its own key, parse and
  /// documented default; only the try/catch scaffolding is shared.
  /// No instance is cached here on purpose: `getInstance()` already
  /// returns the plugin's own cached singleton, while a field cache
  /// could hold a stale store across a reset.
  Future<T> _read<T>({
    required String key,
    required T Function(SharedPreferences prefs, String key) read,
    required T fallback,
    required String label,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return read(prefs, key);
    } catch (e) {
      if (kDebugMode) debugPrint('Error reading $label preference: $e');
      return fallback;
    }
  }

  Future<AppThemeMode> getThemeMode() {
    return _read(
      key: _themeModeKey,
      read: (prefs, key) {
        final value = prefs.getString(key);
        if (value == null) return AppThemeMode.system;
        return AppThemeMode.values.firstWhere(
          (e) => e.name == value,
          orElse: () => AppThemeMode.system,
        );
      },
      fallback: AppThemeMode.system,
      label: 'theme mode',
    );
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<AppPresetTheme> getThemePreset() {
    return _read(
      key: _themePresetKey,
      read: (prefs, key) {
        final value = prefs.getString(key);
        if (value == null) return AppPresetTheme.verdigris;
        return AppPresetTheme.values.firstWhere(
          (e) => e.name == value,
          orElse: () => AppPresetTheme.verdigris,
        );
      },
      fallback: AppPresetTheme.verdigris,
      label: 'theme preset',
    );
  }

  Future<void> setThemePreset(AppPresetTheme preset) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themePresetKey, preset.name);
  }

  /// Whether system dynamic color is used instead of the seed preset.
  /// Defaults to false so fresh installs land on the Verdigris house
  /// palette; a stored true (the user picked "System" in Settings)
  /// still wins. A failed read falls back to false as well: dynamic
  /// color is an opt-in, so an unreadable store must never enable it
  /// silently (Miguel's ruling, 21 Dec 2026).
  Future<bool> getUseDynamicColor() {
    return _read(
      key: _dynamicColorKey,
      read: (prefs, key) => prefs.getBool(key) ?? false,
      fallback: false,
      label: 'dynamic color',
    );
  }

  Future<void> setUseDynamicColor(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dynamicColorKey, value);
  }

  /// The stored UI language: [LanguagePreference.auto] or a supported
  /// language code.
  Future<String> getLanguageCode() {
    return _read(
      key: _languageKey,
      read: (prefs, key) => prefs.getString(key) ?? LanguagePreference.auto,
      fallback: LanguagePreference.auto,
      label: 'language',
    );
  }

  Future<void> setLanguageCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code);
  }

  /// Reminders default to off: a fresh install must never post a
  /// notification the user did not ask for.
  Future<bool> getReminderEnabled() {
    return _read(
      key: _reminderEnabledKey,
      read: (prefs, key) => prefs.getBool(key) ?? false,
      fallback: false,
      label: 'reminder enabled',
    );
  }

  Future<void> setReminderEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reminderEnabledKey, value);
  }

  /// Reminder time as minutes after local midnight, so a single integer
  /// survives storage without a format of its own. A stored value
  /// outside the day falls back to the default rather than scheduling
  /// an instant that cannot exist.
  Future<int> getReminderTimeMinutes() {
    return _read(
      key: _reminderTimeKey,
      read: (prefs, key) {
        final value = prefs.getInt(key);
        if (value == null || value < 0 || value >= 24 * 60) {
          return ReminderPreference.defaultTimeMinutes;
        }
        return value;
      },
      fallback: ReminderPreference.defaultTimeMinutes,
      label: 'reminder time',
    );
  }

  Future<void> setReminderTimeMinutes(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_reminderTimeKey, value);
  }
}
