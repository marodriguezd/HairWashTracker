import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Computes when the wash-day reminder should fire: the predicted wash day
/// at the user's chosen time of day.
///
/// Returns `null` when that instant has already passed. A reminder in the
/// past can never fire, and scheduling one anyway would either be dropped
/// by the platform or surface immediately — neither is a reminder for the
/// predicted day.
DateTime? reminderInstantFor({
  required DateTime washDay,
  required int timeMinutes,
  required DateTime now,
}) {
  final instant = DateTime(
    washDay.year,
    washDay.month,
    washDay.day,
    timeMinutes ~/ 60,
    timeMinutes % 60,
  );
  return instant.isAfter(now) ? instant : null;
}

/// Keeps the single wash-day reminder in step with the app state.
///
/// Injectable so the home feature's rescheduling can be tested without
/// the notification plugin's platform channel.
abstract class IReminderService {
  /// Cancels whatever was scheduled, then schedules one reminder for
  /// [nextWashDate] when reminders are enabled and its instant is still in
  /// the future. A `null` [nextWashDate] (no history) only cancels.
  Future<void> syncReminder({
    required bool enabled,
    required int timeMinutes,
    required DateTime? nextWashDate,
    required String title,
    required String body,
    required String channelName,
    DateTime? now,
  });

  Future<void> cancelAll();

  /// Asks the platform for the notification permission. Only ever called
  /// when the user turns reminders on in Settings, never at startup.
  Future<bool> requestPermission();
}

/// The platform calls [ReminderService] depends on, isolated so the
/// scheduling decisions above them stay unit-testable with a fake.
abstract class NotificationGateway {
  Future<void> cancelAll();

  Future<void> schedule({
    required DateTime when,
    required String title,
    required String body,
    required String channelName,
  });

  Future<bool> requestPermission();
}

class ReminderService implements IReminderService {
  final NotificationGateway _gateway;

  ReminderService({NotificationGateway? gateway})
    : _gateway = gateway ?? PluginNotificationGateway();

  @override
  Future<void> syncReminder({
    required bool enabled,
    required int timeMinutes,
    required DateTime? nextWashDate,
    required String title,
    required String body,
    required String channelName,
    DateTime? now,
  }) async {
    // Cancel first, unconditionally: whatever is currently scheduled was
    // computed from older state (events, time or language) and must not
    // survive alongside its replacement.
    await _gateway.cancelAll();
    if (!enabled || nextWashDate == null) return;
    final instant = reminderInstantFor(
      washDay: nextWashDate,
      timeMinutes: timeMinutes,
      now: now ?? DateTime.now(),
    );
    if (instant == null) return;
    await _gateway.schedule(
      when: instant,
      title: title,
      body: body,
      channelName: channelName,
    );
  }

  @override
  Future<void> cancelAll() => _gateway.cancelAll();

  @override
  Future<bool> requestPermission() => _gateway.requestPermission();
}

/// [NotificationGateway] backed by `flutter_local_notifications`.
class PluginNotificationGateway implements NotificationGateway {
  /// The app only ever keeps one scheduled reminder, always under this id.
  static const int reminderId = 0;
  static const String channelId = 'wash_day_reminder';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// The plugin schedules against an explicit timezone database, and it
  /// does not detect the device zone itself: without this, a zoned schedule
  /// would be interpreted in UTC instead of local time.
  ///
  /// Setup failure must never take the app down with it: on a platform or
  /// in an environment the plugin cannot serve, the gateway degrades to a
  /// no-op and the reminder simply never posts.
  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      try {
        final local = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(local.identifier));
      } catch (e) {
        debugPrint('Error resolving local timezone: $e');
      }
      await initializePlugin();
      // The flag is set only on success: setting it before the attempt
      // (as this used to do) poisoned the whole process after a single
      // failure — no later sync ever retried, and the reminder silently
      // never posted (audit finding A7).
      _initialized = true;
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  /// The plugin call itself, extracted so tests can simulate a platform
  /// initialization that fails once and later succeeds.
  @visibleForTesting
  Future<void> initializePlugin() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      ),
    );
  }

  @override
  Future<void> cancelAll() async {
    await _ensureInitialized();
    await _plugin.cancelAll();
  }

  @override
  Future<void> schedule({
    required DateTime when,
    required String title,
    required String body,
    required String channelName,
  }) async {
    await _ensureInitialized();
    await _plugin.zonedSchedule(
      id: reminderId,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(channelId, channelName),
      ),
      // Inexact on purpose: a wash-day reminder does not justify the exact
      // alarm permission Android reserves for clocks and calendars, and
      // inexact scheduling keeps the app free of that permission entirely.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }
}
