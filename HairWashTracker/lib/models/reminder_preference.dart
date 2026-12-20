/// Wash-day reminder vocabulary. Reading and writing the stored values
/// lives in `PreferencesRepository`; this holder only names the default.
///
/// Reminders default to off: a fresh install must never post a notification
/// the user did not ask for, and the platform permission is only requested
/// when the user turns the switch on.
class ReminderPreference {
  /// Default reminder time, 09:00, as minutes after local midnight.
  static const int defaultTimeMinutes = 9 * 60;
}
