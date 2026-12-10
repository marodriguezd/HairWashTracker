import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:home_widget/home_widget.dart';

import '../l10n/app_localizations.dart';
import '../models/language_preference.dart';
import '../models/wash_event.dart';
import '../utils/statistics_calculator.dart';
import 'data_repository.dart';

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

/// Whole calendar days from [from] to [to], counted on civil dates in UTC
/// for the same reason the statistics do: a DST switch must not make
/// tomorrow read as today (or the reverse).
int _civilDayDiff(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

String _lastWashLabel(
    DateTime? lastWash, DateTime now, String Function(String key) tr) {
  if (lastWash == null) return tr('widgetNoWashes');
  final days = _civilDayDiff(lastWash, now);
  if (days <= 0) return tr('statsDueToday');
  if (days == 1) return tr('widgetYesterday');
  return tr('widgetDaysAgo').replaceAll('{days}', '$days');
}

String _nextWashLabel(
    DateTime? nextWash, DateTime now, String Function(String key) tr) {
  if (nextWash == null) return tr('statsKeepLogging');
  final days = _civilDayDiff(now, nextWash);
  if (days <= 0) return tr('statsDueToday');
  if (days == 1) return tr('statsDueTomorrow');
  return tr('widgetInDays').replaceAll('{days}', '$days');
}

/// Derives the widget snapshot for [events] as of [now].
///
/// The next-wash rule mirrors the controller's `nextRecommendedWashDate`:
/// with no history there is no prediction to show, whatever the model's
/// prior would say.
WidgetSnapshot computeWidgetSnapshot(
  List<WashEvent> events, {
  required DateTime now,
  required String Function(String key) tr,
}) {
  DateTime? lastWash;
  for (final event in events) {
    if (lastWash == null || event.date.isAfter(lastWash)) {
      lastWash = event.date;
    }
  }
  final nextWash = events.isEmpty
      ? null
      : StatisticsCalculator.getPrediction(events).nextWashDate;
  final washedToday =
      lastWash != null && dayKeyOf(lastWash) == dayKeyOf(now);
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
      'last_wash_label': _lastWashLabel(lastWash, now, tr),
      'next_wash_label': _nextWashLabel(nextWash, now, tr),
      'washed_today': washedToday,
      'label_last_wash': tr('widgetLastWash'),
      'label_next_wash': tr('widgetNextWash'),
      'wash_today_text': tr('widgetWashToday'),
      'washed_today_text': tr('widgetWashedToday'),
      'today_text': tr('statsDueToday'),
      'yesterday_text': tr('widgetYesterday'),
      'tomorrow_text': tr('statsDueTomorrow'),
      'days_ago_template': tr('widgetDaysAgo'),
      'in_days_template': tr('widgetInDays'),
      'no_washes_text': tr('widgetNoWashes'),
      'next_none_text': tr('statsKeepLogging'),
    },
  );
}

/// Returns [events] with today's wash toggled, without mutating the input.
///
/// This is the repository-level twin of the controller's day toggle, for
/// callers that hold no UI state (the widget background callback). Removing
/// today drops the whole event, note and products included, exactly like
/// toggling the day off in the calendar does.
List<WashEvent> toggledWashEvents(List<WashEvent> events, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final key = dayKeyOf(today);
  if (events.any((event) => event.dayKey == key)) {
    return [
      for (final event in events)
        if (event.dayKey != key) event,
    ];
  }
  return [...events, WashEvent(date: today)];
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
  required IDataRepository repository,
  required IWidgetSyncService widgetSync,
  required String languageCode,
  DateTime? now,
}) async {
  final current = await repository.loadWashEvents();
  final toggled = toggledWashEvents(current, now: now);
  await repository.saveWashEvents(toggled);
  await widgetSync.syncWidget(
    events: toggled,
    tr: (key) => AppLocalizations.stringFor(languageCode, key),
    now: now,
  );
}

/// Effective language for widget texts composed outside the widget tree:
/// the persisted in-app choice when there is one, otherwise the platform
/// locale resolved exactly like the controller resolves `'auto'`.
Future<String> resolveWidgetLanguageCode() async {
  final stored = await LanguagePreference.getLanguageCode();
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
/// repository-level use case instead of the controller.
@pragma('vm:entry-point')
Future<void> widgetBackgroundCallback(Uri? uri) async {
  if (uri?.host != 'wash-today') return;
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await toggleWashTodayViaRepository(
      repository: SharedPreferencesRepository(),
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
/// Injectable so the controller's republishing can be tested without the
/// plugin's platform channel.
abstract class IWidgetSyncService {
  /// Publishes the snapshot derived from [events] and asks the platform to
  /// redraw the widget.
  Future<void> syncWidget({
    required List<WashEvent> events,
    required String Function(String key) tr,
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
    required String Function(String key) tr,
    DateTime? now,
  }) async {
    final snapshot =
        computeWidgetSnapshot(events, now: now ?? DateTime.now(), tr: tr);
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
      'io.github.marodriguezd.hairwashtracker.HairWashWidgetProvider';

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
