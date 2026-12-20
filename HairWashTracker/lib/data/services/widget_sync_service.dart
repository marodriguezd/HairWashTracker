import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale, WidgetsFlutterBinding;
import 'package:home_widget/home_widget.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_generated.dart';
import '../../domain/models/language_preference.dart';
import '../../domain/models/wash_event.dart';
import '../../domain/wash_predictive_model.dart';
import '../repositories/preferences_repository.dart';
import '../repositories/wash_repository.dart';

/// URI the widget's wash-today button broadcasts; the background callback
/// below answers only to this host, so any other interactive element the
/// widget gains later cannot trigger a wash toggle by accident.
const String washTodayWidgetUri = 'homewidget://wash-today';

/// Everything the home-screen widget renders, derived from the event list.
///
/// Two forms of the relative texts are published on purpose: labels composed
/// here (correct the moment they are written) and the raw civil dates plus
/// the localized templates, which let the Android provider re-derive the
/// day counts on its periodic refresh while the app is closed. Only the
/// counts are recomputed natively — the prediction itself always comes from
/// Dart, so the model exists exactly once.
class WidgetSnapshot {
  final DateTime? lastWashDate;
  final DateTime? nextWashDate;
  final bool washedToday;
  final Map<String, Object?> data;

  const WidgetSnapshot({
    required this.lastWashDate,
    required this.nextWashDate,
    required this.washedToday,
    required this.data,
  });
}

String _lastWashLabel(
  DateTime? lastWash,
  DateTime now,
  AppLocalizationsGenerated strings,
) {
  if (lastWash == null) return strings.widgetNoWashes;
  final days = civilDayDiff(lastWash, now);
  if (days <= 0) return strings.statsDueToday;
  if (days == 1) return strings.widgetYesterday;
  return strings.widgetDaysAgo(days);
}

String _nextWashLabel(
  DateTime? nextWash,
  DateTime now,
  AppLocalizationsGenerated strings,
) {
  if (nextWash == null) return strings.statsKeepLogging;
  final days = civilDayDiff(now, nextWash);
  if (days <= 0) return strings.statsDueToday;
  if (days == 1) return strings.statsDueTomorrow;
  return strings.widgetInDays(days);
}

/// Count the raw `{days}` templates below are recovered with.
///
/// The generated getters only expose the formatted string, never the
/// raw message, so a template is recovered by formatting it with this
/// sentinel count and swapping the sentinel back for the `{days}`
/// token the Android provider substitutes into. The swap is exact:
/// the sentinel's digits occur in no translation (the phrases carry
/// no digits of their own).
const int _templateSentinel = 987654321;

String _daysAgoTemplate(AppLocalizationsGenerated strings) => strings
    .widgetDaysAgo(_templateSentinel)
    .replaceAll('$_templateSentinel', '{days}');

String _inDaysTemplate(AppLocalizationsGenerated strings) => strings
    .widgetInDays(_templateSentinel)
    .replaceAll('$_templateSentinel', '{days}');

/// Derives the widget snapshot for [events] as of [now].
///
/// The next-wash rule mirrors the history store's
/// `nextRecommendedWashDate`: with no history there is no prediction to
/// show, whatever the model's prior would say.
WidgetSnapshot computeWidgetSnapshot(
  List<WashEvent> events, {
  required DateTime now,
  required AppLocalizationsGenerated strings,
}) {
  DateTime? lastWash;
  for (final event in events) {
    if (lastWash == null || event.date.isAfter(lastWash)) {
      lastWash = event.date;
    }
  }
  final nextWash = events.isEmpty
      ? null
      : WashPredictiveModel.predict(events).nextWashDate;
  final washedToday = lastWash != null && dayKeyOf(lastWash) == dayKeyOf(now);
  return WidgetSnapshot(
    lastWashDate: lastWash,
    nextWashDate: nextWash,
    washedToday: washedToday,
    data: <String, Object?>{
      // Raw dates: the provider's periodic refresh re-derives the relative
      // texts from these, so they must be the civil dates, at noon like
      // every stored event. A null clears the key (see PluginWidgetGateway),
      // so an erased history cannot leave a stale date behind.
      'last_wash_iso': lastWash?.toIso8601String(),
      'next_wash_iso': nextWash?.toIso8601String(),
      'last_wash_label': _lastWashLabel(lastWash, now, strings),
      'next_wash_label': _nextWashLabel(nextWash, now, strings),
      'washed_today': washedToday,
      'label_last_wash': strings.widgetLastWash,
      'label_next_wash': strings.widgetNextWash,
      'wash_today_text': strings.widgetWashToday,
      'washed_today_text': strings.widgetWashedToday,
      'today_text': strings.statsDueToday,
      'yesterday_text': strings.widgetYesterday,
      'tomorrow_text': strings.statsDueTomorrow,
      'days_ago_template': _daysAgoTemplate(strings),
      'in_days_template': _inDaysTemplate(strings),
      'no_washes_text': strings.widgetNoWashes,
      'next_none_text': strings.statsKeepLogging,
    },
  );
}

/// Returns [events] with today's wash toggled, without mutating the input.
///
/// This is the repository-level twin of the home feature's day toggle,
/// for callers that hold no UI state (the widget background callback).
/// Removing today drops the whole event, note and products included,
/// exactly like toggling the day off in the calendar does.
List<WashEvent> toggledWashEvents(List<WashEvent> events, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final key = dayKeyOf(today);
  if (events.any((event) => event.dayKey == key)) {
    return [
      for (final event in events)
        if (event.dayKey != key) event,
    ];
  }
  return [...events, WashEvent.create(date: today)];
}

/// The shared wash-today use case: toggle today in the store, then publish
/// the re-derived widget snapshot.
///
/// The reminder is deliberately not resynchronized here. This runs in the
/// widget's background isolate, where dragging the notification plugin up
/// for a prediction that has not changed yet buys nothing: the app
/// resynchronizes the reminder from its own state on every launch, and a
/// wash logged from the widget only moves the prediction once the app next
/// derives it.
Future<void> toggleWashTodayViaRepository({
  required WashRepository repository,
  required IWidgetSyncService widgetSync,
  required String languageCode,
  DateTime? now,
}) async {
  final current = await repository.loadWashEvents();
  final toggled = toggledWashEvents(current, now: now);
  await repository.saveWashEvents(toggled);
  await widgetSync.syncWidget(
    events: toggled,
    strings: lookupAppLocalizationsGenerated(Locale(languageCode)),
    now: now,
  );
}

/// Effective language for widget texts composed outside the widget tree:
/// the persisted in-app choice when there is one, otherwise the platform
/// locale resolved exactly like the app shell resolves `'auto'`.
Future<String> resolveWidgetLanguageCode() async {
  final stored = await PreferencesRepository().getLanguageCode();
  if (stored != LanguagePreference.auto &&
      AppLocalizations.isSupported(stored)) {
    return stored;
  }
  final locale = PlatformDispatcher.instance.locale;
  return AppLocalizations.systemDefaultCode(
    locale.languageCode,
    locale.scriptCode,
    locale.countryCode,
  );
}

/// Entry point for taps on the widget's wash-today button.
///
/// Registered with `home_widget` in `main()`; it runs in a background
/// isolate with no UI, which is why the whole flow goes through the
/// repository-level use case instead of the home ViewModel.
@pragma('vm:entry-point')
Future<void> widgetBackgroundCallback(Uri? uri) async {
  if (uri?.host != 'wash-today') return;
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await toggleWashTodayViaRepository(
      repository: WashRepository(),
      widgetSync: WidgetSyncService(),
      languageCode: await resolveWidgetLanguageCode(),
    );
  } catch (e) {
    // A failed toggle must not crash the background isolate: the widget
    // keeps showing the last published state, and the next app launch
    // republishes from the store anyway.
    debugPrint('Error handling widget wash-today tap: $e');
  }
}

/// Keeps the home-screen widget in step with the app state.
///
/// Injectable so the home feature's republishing can be tested without
/// the plugin's platform channel.
abstract class IWidgetSyncService {
  /// Publishes the snapshot derived from [events] and asks the platform to
  /// redraw the widget.
  Future<void> syncWidget({
    required List<WashEvent> events,
    required AppLocalizationsGenerated strings,
    DateTime? now,
  });
}

/// The platform calls [WidgetSyncService] depends on, isolated so the
/// snapshot decisions above them stay unit-testable with a fake.
abstract class WidgetGateway {
  Future<void> saveData(Map<String, Object?> values);
  Future<void> requestUpdate();
}

class WidgetSyncService implements IWidgetSyncService {
  final WidgetGateway _gateway;

  WidgetSyncService({WidgetGateway? gateway})
    : _gateway = gateway ?? PluginWidgetGateway();

  @override
  Future<void> syncWidget({
    required List<WashEvent> events,
    required AppLocalizationsGenerated strings,
    DateTime? now,
  }) async {
    final snapshot = computeWidgetSnapshot(
      events,
      now: now ?? DateTime.now(),
      strings: strings,
    );
    await _gateway.saveData(snapshot.data);
    await _gateway.requestUpdate();
  }
}

/// [WidgetGateway] backed by the `home_widget` plugin.
class PluginWidgetGateway implements WidgetGateway {
  /// Simple name of the Android provider class; must match the class in
  /// `HairWashWidgetProvider.kt` and the manifest receiver.
  static const String androidProviderName = 'HairWashWidgetProvider';
  static const String qualifiedAndroidProviderName =
      'com.marodriguezd.hairwashtracker.HairWashWidgetProvider';

  @override
  Future<void> saveData(Map<String, Object?> values) async {
    for (final entry in values.entries) {
      final value = entry.value;
      if (value is bool) {
        await HomeWidget.saveWidgetData<bool>(entry.key, value);
      } else {
        // Strings, and nulls: saving a null removes the key natively, so a
        // date whose history was erased cannot linger in the widget store.
        await HomeWidget.saveWidgetData<String>(entry.key, value as String?);
      }
    }
  }

  @override
  Future<void> requestUpdate() => HomeWidget.updateWidget(
    androidName: androidProviderName,
    qualifiedAndroidName: qualifiedAndroidProviderName,
  );
}
