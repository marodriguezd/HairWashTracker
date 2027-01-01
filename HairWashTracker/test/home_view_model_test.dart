import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/features/stats/stats_view_model.dart';
import 'package:hair_wash_tracker/domain/models/wash_event.dart';
import 'package:hair_wash_tracker/features/home/home_view_model.dart';
import 'package:hair_wash_tracker/data/repositories/preferences_repository.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:hair_wash_tracker/data/services/reminder_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockDataRepository implements WashRepository {
  List<WashEvent> events = [];
  bool saveCalled = false;
  bool loadCalled = false;
  bool clearCalled = false;

  @override
  Future<List<WashEvent>> loadWashEvents() async {
    loadCalled = true;
    return events;
  }

  @override
  Future<void> saveWashEvents(List<WashEvent> events) async {
    saveCalled = true;
    this.events = List.from(events);
  }

  @override
  Future<void> clearWashEvents() async {
    clearCalled = true;
    events.clear();
  }
}

/// Records reminder syncs instead of scheduling real notifications.
class FakeReminderService implements IReminderService {
  int syncCalls = 0;
  int permissionRequests = 0;
  bool? lastEnabled;
  String? lastTitle;
  String? lastBody;
  DateTime? lastNextWashDate;
  bool lastNextWashDateWasNull = false;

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
    syncCalls++;
    lastEnabled = enabled;
    lastTitle = title;
    lastBody = body;
    lastNextWashDate = nextWashDate;
    lastNextWashDateWasNull = nextWashDate == null;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }
}

void main() {
  // Ensure SharedPreferences is mocked since ThemePreference uses SharedPreferences.getInstance()
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('HomeViewModel Tests', () {
    late MockDataRepository mockRepository;
    late HomeViewModel home;

    setUp(() {
      mockRepository = MockDataRepository();
      home = HomeViewModel(repository: mockRepository);
    });

    test('Initial state loads correctly', () async {
      // Allow async initial loads to finish
      await Future<void>.delayed(Duration.zero);
      expect(mockRepository.loadCalled, isTrue);
      expect(home.history.events, isEmpty);
    });

    test('toggleWashDay adds and removes wash events', () async {
      await Future<void>.delayed(Duration.zero);
      final day = DateTime(2026, 7, 2);

      // Verify toggle wash day on
      home.toggleWashDay(day);
      expect(home.history.isWashDay(day), isTrue);
      expect(home.history.events.length, 1);
      expect(mockRepository.saveCalled, isTrue);

      // Verify toggle wash day off
      mockRepository.saveCalled = false;
      home.toggleWashDay(day);
      expect(home.history.isWashDay(day), isFalse);
      expect(home.history.events, isEmpty);
      expect(mockRepository.saveCalled, isTrue);
    });

    test('toggleWashDay ignores days in the future', () async {
      await Future<void>.delayed(Duration.zero);
      final tomorrow = DateTime.now().add(const Duration(days: 1));

      home.toggleWashDay(tomorrow);

      // A wash cannot be logged before it happens: no event, no save.
      expect(home.history.isWashDay(tomorrow), isFalse);
      expect(home.history.events, isEmpty);
      expect(mockRepository.saveCalled, isFalse);

      // Today itself stays toggleable.
      final today = DateTime.now();
      home.toggleWashDay(today);
      expect(home.history.isWashDay(today), isTrue);
      expect(mockRepository.saveCalled, isTrue);
    });

    test('refreshEventsFromStorage picks up a widget-side wash instead of overwriting it', () async {
      await Future<void>.delayed(Duration.zero);
      final widgetDay = DateTime(2026, 7, 2);
      final inAppDay = DateTime(2026, 7, 5);

      // The widget's background isolate writes through its own
      // repository instance while the app is backgrounded (audit A3).
      mockRepository.events = [WashEvent(date: widgetDay)];

      await home.refreshEventsFromStorage();
      expect(home.history.isWashDay(widgetDay), isTrue);

      // The next in-app toggle must not silently drop the widget's day.
      home.toggleWashDay(inAppDay);
      expect(home.history.isWashDay(widgetDay), isTrue);
      expect(home.history.isWashDay(inAppDay), isTrue);
      expect(mockRepository.events.length, 2);
    });

    test(
      'setWashDetails replaces details on an existing wash and persists',
      () async {
        await Future<void>.delayed(Duration.zero);
        final day = DateTime(2026, 7, 2);
        home.toggleWashDay(day);
        mockRepository.saveCalled = false;

        home.setWashDetails(
          day,
          note: 'Felt light',
          products: ['Shampoo', 'Hair mask'],
        );

        final event = home.history.getEventsForDay(day).single;
        expect(event.date, DateTime(2026, 7, 2, 12));
        expect(event.note, 'Felt light');
        expect(event.products, ['Shampoo', 'Hair mask']);
        expect(home.history.hasWashDetails(day), isTrue);
        expect(mockRepository.saveCalled, isTrue);
        expect(mockRepository.events.single.note, 'Felt light');

        // Clearing the fields clears the details, not the wash.
        home.setWashDetails(day, note: '  ', products: const []);
        expect(home.history.getEventsForDay(day).single.hasDetails, isFalse);
        expect(home.history.isWashDay(day), isTrue);
      },
    );

    test('setWashDetails sets the kind and keeps it when omitted', () async {
      await Future<void>.delayed(Duration.zero);
      final day = DateTime(2026, 7, 2);
      home.toggleWashDay(day);
      expect(home.history.getEventsForDay(day).single.kind, WashKind.simple);

      home.setWashDetails(day, kind: WashKind.mask);
      expect(home.history.getEventsForDay(day).single.kind, WashKind.mask);
      expect(mockRepository.events.single.kind, WashKind.mask);

      // Editing only the text afterwards must not reset the kind.
      home.setWashDetails(day, note: 'Felt light');
      final event = home.history.getEventsForDay(day).single;
      expect(event.kind, WashKind.mask);
      expect(event.note, 'Felt light');

      home.setWashDetails(day, kind: WashKind.simple);
      expect(home.history.getEventsForDay(day).single.kind, WashKind.simple);
    });

    test('isTreatedWashDay follows the kind and only on wash days', () async {
      await Future<void>.delayed(Duration.zero);
      final day = DateTime(2026, 7, 2);
      final plainDay = DateTime(2026, 7, 5);

      expect(home.history.isTreatedWashDay(day), isFalse);

      home.toggleWashDay(day);
      expect(home.history.isTreatedWashDay(day), isFalse);

      home.setWashDetails(day, kind: WashKind.treatment);
      expect(home.history.isTreatedWashDay(day), isTrue);
      expect(home.history.isTreatedWashDay(plainDay), isFalse);
    });

    test('setWashDetails never creates a wash day', () async {
      await Future<void>.delayed(Duration.zero);
      final day = DateTime(2026, 7, 2);

      home.setWashDetails(day, note: 'Felt light');

      expect(home.history.isWashDay(day), isFalse);
      expect(home.history.events, isEmpty);
      expect(mockRepository.saveCalled, isFalse);
    });

    test('setWashDetails ignores future days', () async {
      await Future<void>.delayed(Duration.zero);
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      // Seed a future event directly in the store: even then the editor
      // path must not touch it, matching the toggle's future block.
      mockRepository.events = [WashEvent(date: tomorrow)];
      final seeded = HomeViewModel(repository: mockRepository);
      await Future<void>.delayed(Duration.zero);
      mockRepository.saveCalled = false;

      seeded.setWashDetails(tomorrow, note: 'Too soon');

      expect(seeded.history.getEventsForDay(tomorrow).single.note, isNull);
      expect(mockRepository.saveCalled, isFalse);
      seeded.dispose();
    });

    test('Month navigation works', () {
      final initialDate = home.history.focusedDay;
      // The calendar's page callback is the only month navigation in
      // production: it hands the store a day in the newly shown month.
      home.history.setFocusedDay(
        DateTime(initialDate.year, initialDate.month + 1),
      );
      expect(home.history.focusedDay.month, (initialDate.month % 12) + 1);

      home.history.setFocusedDay(initialDate);
      expect(home.history.focusedDay.month, initialDate.month);
    });

    test('setFocusedDay keeps the focused day in the local-noon frame', () {
      home.history.setFocusedDay(DateTime.utc(2026, 7, 1));

      expect(home.history.focusedDay.isUtc, isFalse);
      expect(home.history.focusedDay, DateTime(2026, 7, 1, 12));
    });

    test('duplicate days from storage collapse into one event', () async {
      final repository = MockDataRepository()
        ..events = [
          WashEvent(date: DateTime(2026, 7, 2, 8)),
          WashEvent(date: DateTime(2026, 7, 2, 20)),
          WashEvent(date: DateTime(2026, 7, 5)),
        ];
      final deduped = HomeViewModel(repository: repository);

      await Future<void>.delayed(Duration.zero);

      expect(deduped.history.events, hasLength(2));
      expect(deduped.history.isWashDay(DateTime(2026, 7, 2)), isTrue);
      final stats = StatsViewModel(
        history: deduped.history,
        appViewModel: deduped.appViewModel,
      );
      expect(stats.totalWashes, 2);
    });

    test(
      'toggling a wash day resyncs the reminder with the new prediction',
      () async {
        final reminders = FakeReminderService();
        final withReminders = HomeViewModel(
          repository: MockDataRepository(),
          reminderService: reminders,
        );
        await Future<void>.delayed(Duration.zero);
        // Reminders are enabled through the persisted preference: the
        // settings feature owns the switch, and the sync reads the
        // preference back on every pass.
        await PreferencesRepository().setReminderEnabled(true);
        reminders.syncCalls = 0;

        withReminders.toggleWashDay(DateTime(2026, 7, 2));
        await Future<void>.delayed(Duration.zero);

        expect(reminders.syncCalls, greaterThanOrEqualTo(1));
        expect(reminders.lastNextWashDate, isNotNull);
      },
    );
  });
}
