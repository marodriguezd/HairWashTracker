import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted wash-day reminder settings. Mirrors the [ThemePreference]
/// pattern.
///
/// Reminders default to off: a fresh install must never post a notification
/// the user did not ask for, and the platform permission is only requested
/// when the user turns the switch on.
class ReminderPreference {
  static const String _enabledKey = 'reminder_enabled';
  static const String _timeKey = 'reminder_time_minutes';

  /// Default reminder time, 09:00, as minutes after local midnight.
  static const int defaultTimeMinutes = 9 * 60;

  static Future<bool> getEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_enabledKey) ?? false;
    } catch (e) {
      debugPrint('Error reading reminder enabled preference: $e');
      return false;
    }
  }

  static Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);
  }

  /// Reminder time as minutes after local midnight, so a single integer
  /// survives storage without a format of its own.
  static Future<int> getTimeMinutes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getInt(_timeKey);
      if (value == null || value < 0 || value >= 24 * 60) {
        return defaultTimeMinutes;
      }
      return value;
    } catch (e) {
      debugPrint('Error reading reminder time preference: $e');
      return defaultTimeMinutes;
    }
  }

  static Future<void> setTimeMinutes(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_timeKey, value);
  }
}
