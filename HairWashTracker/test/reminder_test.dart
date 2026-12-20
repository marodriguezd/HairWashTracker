import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications_platform_interface/flutter_local_notifications_platform_interface.dart';
import 'package:hair_wash_tracker/data/repositories/preferences_repository.dart';
import 'package:hair_wash_tracker/domain/models/reminder_preference.dart';
import 'package:hair_wash_tracker/data/services/reminder_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records gateway calls instead of touching the platform channel, so the
/// scheduling decisions in [ReminderService] can be asserted directly.
class FakeNotificationGateway implements NotificationGateway {
  int cancelAllCalls = 0;
  int permissionRequests = 0;
  final List<DateTime> scheduled = [];
  String? lastTitle;
  String? lastBody;
  String? lastChannelName;

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
  }

  @override
  Future<void> schedule({
    required DateTime when,
    required String title,
    required String body,
    required String channelName,
  }) async {
    scheduled.add(when);
    lastTitle = title;
    lastBody = body;
    lastChannelName = channelName;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }
}

void main() {
  group('reminderInstantFor', () {
    test('future wash day fires at the chosen time that day', () {
      final instant = reminderInstantFor(
        washDay: DateTime(2026, 7, 10, 12),
        timeMinutes: 9 * 60 + 30,
        now: DateTime(2026, 7, 8, 15, 0),
      );

      expect(instant, DateTime(2026, 7, 10, 9, 30));
    });

    test('wash day today, before the chosen time, fires today', () {
      final instant = reminderInstantFor(
        washDay: DateTime(2026, 7, 10, 12),
        timeMinutes: 9 * 60,
        now: DateTime(2026, 7, 10, 8, 15),
      );

      expect(instant, DateTime(2026, 7, 10, 9, 0));
    });

    test('wash day today, after the chosen time, does not fire', () {
      final instant = reminderInstantFor(
        washDay: DateTime(2026, 7, 10, 12),
        timeMinutes: 9 * 60,
        now: DateTime(2026, 7, 10, 9, 30),
      );

      expect(instant, isNull);
    });

    test('wash day in the past does not fire', () {
      final instant = reminderInstantFor(
        washDay: DateTime(2026, 7, 1, 12),
        timeMinutes: 9 * 60,
        now: DateTime(2026, 7, 8, 8, 0),
      );

      expect(instant, isNull);
    });
  });

  group('ReminderService', () {
    late FakeNotificationGateway gateway;
    late ReminderService service;

    setUp(() {
      gateway = FakeNotificationGateway();
      service = ReminderService(gateway: gateway);
    });

    Future<void> sync({bool enabled = true, DateTime? nextWashDate}) {
      return service.syncReminder(
        enabled: enabled,
        timeMinutes: 9 * 60,
        nextWashDate: nextWashDate,
        title: 'Hair Wash Tracker',
        body: 'Today is your predicted wash day',
        channelName: 'Reminders',
        now: DateTime(2026, 7, 8, 8, 0),
      );
    }

    test(
      'enabled with a future prediction schedules exactly one reminder',
      () async {
        await sync(nextWashDate: DateTime(2026, 7, 10, 12));

        expect(gateway.cancelAllCalls, 1);
        expect(gateway.scheduled, [DateTime(2026, 7, 10, 9, 0)]);
        expect(gateway.lastBody, 'Today is your predicted wash day');
      },
    );

    test('disabled cancels and schedules nothing', () async {
      await sync(enabled: false, nextWashDate: DateTime(2026, 7, 10, 12));

      expect(gateway.cancelAllCalls, 1);
      expect(gateway.scheduled, isEmpty);
    });

    test(
      'no prediction (empty history) cancels and schedules nothing',
      () async {
        await sync(nextWashDate: null);

        expect(gateway.cancelAllCalls, 1);
        expect(gateway.scheduled, isEmpty);
      },
    );

    test(
      'a prediction whose reminder time already passed is not scheduled',
      () async {
        // Wash day is today and it is already past the 09:00 reminder time
        // relative to the fixed "now" used by the other tests in this group.
        await service.syncReminder(
          enabled: true,
          timeMinutes: 9 * 60,
          nextWashDate: DateTime(2026, 7, 8, 12),
          title: 'Hair Wash Tracker',
          body: 'Today is your predicted wash day',
          channelName: 'Reminders',
          now: DateTime(2026, 7, 8, 10, 0),
        );

        expect(gateway.cancelAllCalls, 1);
        expect(gateway.scheduled, isEmpty);
      },
    );

    test('cancelAll and requestPermission delegate to the gateway', () async {
      await service.cancelAll();
      expect(await service.requestPermission(), isTrue);

      expect(gateway.cancelAllCalls, 1);
      expect(gateway.permissionRequests, 1);
    });
  });

  group('PluginNotificationGateway initialization', () {
    setUp(() {
      // A plain platform instance (not the Android subtype) makes the
      // plugin resolve no platform implementation under tests, so
      // requestPermission returns false without channel traffic; the
      // initialization attempts are what this group asserts.
      FlutterLocalNotificationsPlatform.instance = _FakeNotificationsPlatform();
    });

    // A gateway whose platform initialization fails a set number of
    // times before succeeding, as a transient platform error would.
    test('a failed initialization is retried on the next call', () async {
      final gateway = _FlakyInitGateway(failures: 1);

      // requestPermission drives _ensureInitialized and then resolves
      // no Android implementation under tests, so it returns false
      // without further platform traffic.
      expect(await gateway.requestPermission(), isFalse);
      expect(gateway.initAttempts, 1);

      expect(await gateway.requestPermission(), isFalse);
      // The second call retried the initialization instead of treating
      // the gateway as initialized after the failure (audit A7).
      expect(gateway.initAttempts, 2);

      // Once initialized, later calls do not initialize again.
      expect(await gateway.requestPermission(), isFalse);
      expect(gateway.initAttempts, 2);
    });
  });

  group('PreferencesRepository reminder values', () {
    final preferences = PreferencesRepository();

    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('defaults to off at 09:00', () async {
      expect(await preferences.getReminderEnabled(), isFalse);
      expect(
        await preferences.getReminderTimeMinutes(),
        ReminderPreference.defaultTimeMinutes,
      );
      expect(ReminderPreference.defaultTimeMinutes, 9 * 60);
    });

    test('enabled and time survive a write/read round-trip', () async {
      await preferences.setReminderEnabled(true);
      await preferences.setReminderTimeMinutes(20 * 60 + 45);

      expect(await preferences.getReminderEnabled(), isTrue);
      expect(await preferences.getReminderTimeMinutes(), 20 * 60 + 45);
    });

    test('an out-of-range stored time falls back to the default', () async {
      SharedPreferences.setMockInitialValues({'reminder_time_minutes': 9999});

      expect(
        await preferences.getReminderTimeMinutes(),
        ReminderPreference.defaultTimeMinutes,
      );
    });
  });
}

/// [PluginNotificationGateway] whose plugin initialization fails
/// [failures] times before succeeding.
class _FlakyInitGateway extends PluginNotificationGateway {
  _FlakyInitGateway({required this.failures});

  final int failures;
  int initAttempts = 0;

  @override
  Future<void> initializePlugin() async {
    initAttempts++;
    if (initAttempts <= failures) {
      throw Exception('platform init failed');
    }
  }
}

/// Stand-in platform instance for the gateway tests: extending the
/// platform class passes its token check, and not being the Android
/// subtype is precisely what the tests rely on.
class _FakeNotificationsPlatform extends FlutterLocalNotificationsPlatform {}
