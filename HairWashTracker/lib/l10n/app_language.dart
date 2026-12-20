import 'package:flutter/widgets.dart';

/// Supported UI languages: the five most widely spoken European languages
/// (English, Spanish, German, French, Italian) plus Simplified Chinese.
///
/// This file holds locale *identity* only — which languages exist, their
/// native names and how a raw OS locale resolves to one of them. The
/// user-visible strings themselves live in the ARB files next to it and
/// reach the UI through the generated `AppLocalizations` class.
enum AppLanguage {
  english('en', 'English'),
  spanish('es', 'Español'),
  german('de', 'Deutsch'),
  french('fr', 'Français'),
  italian('it', 'Italiano'),
  chinese('zh', '中文（简体）');

  final String code;
  final String nativeName;

  const AppLanguage(this.code, this.nativeName);

  Locale get locale => Locale(code);

  static const List<AppLanguage> supported = AppLanguage.values;

  static const List<String> supportedCodes = [
    'en',
    'es',
    'de',
    'fr',
    'it',
    'zh',
  ];

  /// Maps a raw locale language code (e.g. from the OS) to a supported
  /// app language. Regional variants fall back to their base language;
  /// Traditional Chinese script variants fall back to English rather than
  /// receiving Simplified text; anything unknown resolves to English.
  static String systemDefaultCode([
    String? languageCode,
    String? scriptCode,
    String? countryCode,
  ]) {
    final lang = (languageCode ?? '').toLowerCase();
    return switch (lang) {
      'en' || 'es' || 'de' || 'fr' || 'it' => lang,
      'zh' => _resolveChineseVariant(scriptCode, countryCode),
      _ => 'en',
    };
  }

  /// Resolves a Chinese locale to Simplified Chinese or to English.
  ///
  /// The app ships Simplified text only, so a Traditional variant —
  /// the Hant script, or a Taiwan, Hong Kong or Macao locale — falls
  /// back to English rather than receiving Simplified text it did not
  /// ask for.
  static String _resolveChineseVariant(
    String? scriptCode,
    String? countryCode,
  ) {
    final script = (scriptCode ?? '').toLowerCase();
    final country = (countryCode ?? '').toUpperCase();
    if (script == 'hant' ||
        country == 'TW' ||
        country == 'HK' ||
        country == 'MO') {
      return 'en';
    }
    return 'zh';
  }

  static bool isSupported(String? code) =>
      code != null && supportedCodes.contains(code.trim());
}
