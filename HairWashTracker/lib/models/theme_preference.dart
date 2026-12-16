import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { system, light, dark }

/// Accent presets. The first nine are Project Mountain's theme
/// families, adopted as the house identity across the fleet; Verdigris
/// leads because it is the default. The last four are this app's
/// original presets, kept as options — their stored names are part of
/// the persisted preference format and must not change.
enum AppPresetTheme {
  verdigris,
  mocha,
  blossom,
  midnight,
  dawn,
  twilight,
  forest,
  sunset,
  arctic,
  warmCoral,
  lavenderMist,
  sageMist,
  oceanBlue,
}

class ThemePreference {
  static const String _key = 'theme_mode';
  static const String _presetKey = 'theme_preset';
  static const String _dynamicKey = 'use_dynamic_color';

  static Future<AppThemeMode> getThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_key);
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

  static Future<void> setThemeMode(AppThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  static Future<AppPresetTheme> getThemePreset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_presetKey);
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

  static Future<void> setThemePreset(AppPresetTheme preset) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_presetKey, preset.name);
  }

  /// Whether system dynamic color is used instead of the seed preset.
  /// Defaults to false so fresh installs land on the Verdigris house
  /// palette; a stored true (the user picked "System" in Settings)
  /// still wins.
  static Future<bool> getUseDynamicColor() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_dynamicKey) ?? false;
    } catch (e) {
      debugPrint('Error reading dynamic color preference: $e');
      return true;
    }
  }

  static Future<void> setUseDynamicColor(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dynamicKey, value);
  }
}
