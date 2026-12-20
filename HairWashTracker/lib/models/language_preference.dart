/// Persisted UI language vocabulary: `'auto'` follows the system locale,
/// otherwise one of the [AppLocalizations.supportedCodes] codes (`en`,
/// `es`, `de`, `fr`, `it`, `zh`). Reading and writing the stored value
/// lives in `PreferencesRepository`; this holder only names the sentinel.
class LanguagePreference {
  static const String auto = 'auto';
}
