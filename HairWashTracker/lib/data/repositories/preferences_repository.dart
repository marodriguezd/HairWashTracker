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

  Future<AppThemeMode> getThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_themeModeKey);
      if (value == null) return AppThemeMode.system;
      return AppThemeMode.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AppThemeMode.system,
      );
    } catch (e) {
      debugPrint('Error reading theme mode preference: $e');
      return AppThemeMode.system;
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<AppPresetTheme> getThemePreset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_themePresetKey);
      if (value == null) return AppPresetTheme.verdigris;
      return AppPresetTheme.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AppPresetTheme.verdigris,
      );
    } catch (e) {
      debugPrint('Error reading theme preset preference: $e');
      return AppPresetTheme.verdigris;
    }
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
  Future<bool> getUseDynamicColor() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_dynamicColorKey) ?? false;
    } catch (e) {
      debugPrint('Error reading dynamic color preference: $e');
      return false;
    }
  }

  Future<void> setUseDynamicColor(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dynamicColorKey, value);
  }

  /// The stored UI language: [LanguagePreference.auto] or a supported
  /// language code.
  Future<String> getLanguageCode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_languageKey) ?? LanguagePreference.auto;
    } catch (e) {
      debugPrint('Error reading language preference: $e');
      return LanguagePreference.auto;
    }
  }

  Future<void> setLanguageCode(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code);
  }

  /// Reminders default to off: a fresh install must never post a
  /// notification the user did not ask for.
  Future<bool> getReminderEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_reminderEnabledKey) ?? false;
    } catch (e) {
      debugPrint('Error reading reminder enabled preference: $e');
      return false;
    }
  }

  Future<void> setReminderEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reminderEnabledKey, value);
  }

  /// Reminder time as minutes after local midnight, so a single integer
  /// survives storage without a format of its own. A stored value
  /// outside the day falls back to the default rather than scheduling
  /// an instant that cannot exist.
  Future<int> getReminderTimeMinutes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getInt(_reminderTimeKey);
      if (value == null || value < 0 || value >= 24 * 60) {
        return ReminderPreference.defaultTimeMinutes;
      }
      return value;
    } catch (e) {
      debugPrint('Error reading reminder time preference: $e');
      return ReminderPreference.defaultTimeMinutes;
    }
  }

  Future<void> setReminderTimeMinutes(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_reminderTimeKey, value);
  }
}
