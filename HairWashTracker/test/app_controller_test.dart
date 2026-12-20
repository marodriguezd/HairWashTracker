import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';
import 'package:hair_wash_tracker/models/theme_preference.dart';
import 'package:hair_wash_tracker/models/wash_event.dart';
import 'package:hair_wash_tracker/providers/app_controller.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:hair_wash_tracker/data/services/file_operations_service.dart';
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

/// A repository whose store wipe fails, as a full disk or a plugin error would.
class ThrowingClearRepository extends MockDataRepository {
  @override
  Future<void> clearWashEvents() async => throw Exception('store wipe failed');
}

class MockFileOperations implements IFileOperations {
  String exportedContent = '{}';
  List<WashEvent> importedEvents = [WashEvent(date: DateTime(2026, 7, 2))];
  bool importCalled = false;
  bool shareCalled = false;
  String? sharedFilename;

  @override
  Future<String> exportToJson(List<WashEvent> events) async => exportedContent;

  @override
  Future<List<WashEvent>> importFromBackup(String filePath) async {
    importCalled = true;
    return importedEvents;
  }

  @override
  Future<void> shareFile(String content, String filename) async {
    shareCalled = true;
    sharedFilename = filename;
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
  Future<void> cancelAll() async {}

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

  group('AppController Tests', () {
    late MockDataRepository mockRepository;
    late MockFileOperations mockFileOps;
    late AppController controller;

    setUp(() {
      mockRepository = MockDataRepository();
      mockFileOps = MockFileOperations();
      controller = AppController(
        repository: mockRepository,
        fileOperations: mockFileOps,
      );
    });

    test('Initial state loads correctly', () async {
      // Allow async initial loads to finish
      await Future<void>.delayed(Duration.zero);
      expect(mockRepository.loadCalled, isTrue);
      expect(controller.selectedEvents, isEmpty);
      expect(controller.themeMode, AppThemeMode.system);
    });

    test('toggleWashDay adds and removes wash events', () async {
      await Future<void>.delayed(Duration.zero);
      final day = DateTime(2026, 7, 2);

      // Verify toggle wash day on
      controller.toggleWashDay(day);
      expect(controller.isWashDay(day), isTrue);
      expect(controller.selectedEvents.length, 1);
      expect(mockRepository.saveCalled, isTrue);

      // Verify toggle wash day off
      mockRepository.saveCalled = false;
      controller.toggleWashDay(day);
      expect(controller.isWashDay(day), isFalse);
      expect(controller.selectedEvents, isEmpty);
      expect(mockRepository.saveCalled, isTrue);
    });

    test('toggleWashDay ignores days in the future', () async {
      await Future<void>.delayed(Duration.zero);
      final tomorrow = DateTime.now().add(const Duration(days: 1));

      controller.toggleWashDay(tomorrow);

      // A wash cannot be logged before it happens: no event, no save.
      expect(controller.isWashDay(tomorrow), isFalse);
      expect(controller.selectedEvents, isEmpty);
      expect(mockRepository.saveCalled, isFalse);

      // Today itself stays toggleable.
      final today = DateTime.now();
      controller.toggleWashDay(today);
      expect(controller.isWashDay(today), isTrue);
      expect(mockRepository.saveCalled, isTrue);
    });

    test('refreshEventsFromStorage picks up a widget-side wash instead of overwriting it', () async {
      await Future<void>.delayed(Duration.zero);
      final widgetDay = DateTime(2026, 7, 2);
      final inAppDay = DateTime(2026, 7, 5);

      // The widget's background isolate writes through its own
      // repository instance while the app is backgrounded (audit A3).
      mockRepository.events = [WashEvent(date: widgetDay)];

      await controller.refreshEventsFromStorage();
      expect(controller.isWashDay(widgetDay), isTrue);

      // The next in-app toggle must not silently drop the widget's day.
      controller.toggleWashDay(inAppDay);
      expect(controller.isWashDay(widgetDay), isTrue);
      expect(controller.isWashDay(inAppDay), isTrue);
      expect(mockRepository.events.length, 2);
    });

    test(
      'setWashDetails replaces details on an existing wash and persists',
      () async {
        await Future<void>.delayed(Duration.zero);
        final day = DateTime(2026, 7, 2);
        controller.toggleWashDay(day);
        mockRepository.saveCalled = false;

        controller.setWashDetails(
          day,
          note: 'Felt light',
          products: ['Shampoo', 'Hair mask'],
        );

        final event = controller.getEventsForDay(day).single;
        expect(event.date, DateTime(2026, 7, 2, 12));
        expect(event.note, 'Felt light');
        expect(event.products, ['Shampoo', 'Hair mask']);
        expect(controller.hasWashDetails(day), isTrue);
        expect(mockRepository.saveCalled, isTrue);
        expect(mockRepository.events.single.note, 'Felt light');

        // Clearing the fields clears the details, not the wash.
        controller.setWashDetails(day, note: '  ', products: const []);
        expect(controller.getEventsForDay(day).single.hasDetails, isFalse);
        expect(controller.isWashDay(day), isTrue);
      },
    );

    test('setWashDetails never creates a wash day', () async {
      await Future<void>.delayed(Duration.zero);
      final day = DateTime(2026, 7, 2);

      controller.setWashDetails(day, note: 'Felt light');

      expect(controller.isWashDay(day), isFalse);
      expect(controller.selectedEvents, isEmpty);
      expect(mockRepository.saveCalled, isFalse);
    });

    test('setWashDetails ignores future days', () async {
      await Future<void>.delayed(Duration.zero);
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      // Seed a future event directly in the store: even then the editor
      // path must not touch it, matching the toggle's future block.
      mockRepository.events = [WashEvent(date: tomorrow)];
      final seeded = AppController(
        repository: mockRepository,
        fileOperations: mockFileOps,
      );
      await Future<void>.delayed(Duration.zero);
      mockRepository.saveCalled = false;

      seeded.setWashDetails(tomorrow, note: 'Too soon');

      expect(seeded.getEventsForDay(tomorrow).single.note, isNull);
      expect(mockRepository.saveCalled, isFalse);
      seeded.dispose();
    });

    test('Month navigation works', () {
      final initialDate = controller.focusedDay;
      controller.nextMonth();
      expect(controller.focusedDay.month, (initialDate.month % 12) + 1);

      controller.previousMonth();
      expect(controller.focusedDay.month, initialDate.month);
    });

    test('Theme setting updates state', () {
      controller.setThemeMode(AppThemeMode.dark);
      expect(controller.themeMode, AppThemeMode.dark);
    });

    test('clearAllData clears state and repository', () async {
      await Future<void>.delayed(Duration.zero);
      controller.toggleWashDay(DateTime(2026, 7, 2));

      await controller.clearAllData();
      expect(controller.selectedEvents, isEmpty);
      expect(mockRepository.clearCalled, isTrue);
    });

    test('exportData shares a dated .json backup', () async {
      await controller.exportData();

      expect(mockFileOps.shareCalled, isTrue);
      expect(
        mockFileOps.sharedFilename,
        startsWith('hair_wash_tracker_backup_'),
      );
      expect(mockFileOps.sharedFilename, endsWith('.json'));
    });

    test('averageInterval, medianInterval and nextRecommendedWashDate expose correct values', () async {
      await Future<void>.delayed(Duration.zero);
      expect(controller.averageInterval, 0.0);
      expect(controller.medianInterval, 0.0);
      expect(controller.nextRecommendedWashDate, isNull);

      controller.toggleWashDay(DateTime(2026, 7, 2));
      expect(controller.averageInterval, 0.0);
      expect(controller.medianInterval, 0.0);
      // Single event: uses prior of 3 days
      expect(controller.nextRecommendedWashDate, isNotNull);
      expect(
        controller.nextRecommendedWashDate!.isAfter(
          DateTime(2026, 7, 2, 12, 0, 0),
        ),
        isTrue,
      );

      controller.toggleWashDay(DateTime(2026, 7, 6)); // 4 days later
      expect(controller.averageInterval, 4.0);
      expect(controller.medianInterval, 4.0); // same as avg for 1 interval
      // With EWMA, next wash should be after the last wash
      expect(controller.nextRecommendedWashDate, isNotNull);
      expect(
        controller.nextRecommendedWashDate!.isAfter(
          DateTime(2026, 7, 6, 12, 0, 0),
        ),
        isTrue,
      );
    });

    test(
      'predictedWashDates returns predictions from last wash forward',
      () async {
        await Future<void>.delayed(Duration.zero);
        expect(controller.predictedWashDates, isEmpty);

        controller.toggleWashDay(DateTime(2026, 7, 2));
        controller.toggleWashDay(DateTime(2026, 7, 5)); // 3-day interval

        final predicted = controller.predictedWashDates;
        expect(predicted, isNotEmpty);

        // All predictions should be after the last wash
        for (final date in predicted) {
          expect(date.isAfter(DateTime(2026, 7, 5, 12, 0, 0)), isTrue);
        }
      },
    );

    test('isPredictedWashDay returns true for predicted dates', () async {
      await Future<void>.delayed(Duration.zero);
      controller.toggleWashDay(DateTime(2026, 7, 2));
      controller.toggleWashDay(DateTime(2026, 7, 5)); // 3-day interval

      // predictedWashDates only includes future dates
      // So check that the first predicted date returns true
      final predicted = controller.predictedWashDates;
      if (predicted.isNotEmpty) {
        expect(controller.isPredictedWashDay(predicted.first), isTrue);
      }

      // A non-predicted day should return false
      expect(controller.isPredictedWashDay(DateTime(2020, 1, 1)), isFalse);

      // Past wash days should not be marked as predicted
      expect(controller.isPredictedWashDay(DateTime(2026, 7, 2)), isFalse);
      expect(controller.isPredictedWashDay(DateTime(2026, 7, 5)), isFalse);
    });

    test('themePreset loading and updating works', () async {
      await Future<void>.delayed(Duration.zero);
      expect(controller.themePreset, AppPresetTheme.verdigris);

      controller.setThemePreset(AppPresetTheme.lavenderMist);
      expect(controller.themePreset, AppPresetTheme.lavenderMist);
    });

    test('dynamic color defaults to off and preset opts out', () async {
      await Future<void>.delayed(Duration.zero);
      expect(controller.useDynamicColor, isFalse);

      controller.setThemePreset(AppPresetTheme.oceanBlue);
      expect(controller.useDynamicColor, isFalse);
      expect(controller.themePreset, AppPresetTheme.oceanBlue);

      controller.setUseDynamicColor(true);
      expect(controller.useDynamicColor, isTrue);
    });

    test('importData reports a cancelled picker without importing', () async {
      final repository = MockDataRepository();
      final ops = MockFileOperations();
      final cancelled = AppController(
        repository: repository,
        fileOperations: ops,
        pickFile: () async => null,
      );
      await Future<void>.delayed(Duration.zero);

      expect(await cancelled.importData(), isFalse);
      expect(ops.importCalled, isFalse);
      expect(cancelled.selectedEvents, isEmpty);
    });

    test('importData restores a 1.0.x .csv copy', () async {
      final ops = MockFileOperations();
      final importing = AppController(
        repository: MockDataRepository(),
        fileOperations: ops,
        pickFile: () async => '/tmp/legacy_backup.csv',
      );
      await Future<void>.delayed(Duration.zero);

      expect(await importing.importData(), isTrue);
      expect(ops.importCalled, isTrue);
      expect(importing.selectedEvents, hasLength(1));
    });

    test('importData imports the picked file and returns true', () async {
      final repository = MockDataRepository();
      final ops = MockFileOperations();
      final importing = AppController(
        repository: repository,
        fileOperations: ops,
        pickFile: () async => '/tmp/backup.json',
      );
      await Future<void>.delayed(Duration.zero);

      expect(await importing.importData(), isTrue);
      expect(ops.importCalled, isTrue);
      expect(importing.selectedEvents, hasLength(1));
      expect(importing.totalWashes, 1);
    });

    test('month navigation clamps the day instead of overflowing', () {
      controller.setFocusedDay(DateTime(2026, 1, 31));
      controller.nextMonth();
      expect(controller.focusedDay, DateTime(2026, 2, 28, 12));

      controller.nextMonth();
      expect(controller.focusedDay, DateTime(2026, 3, 28, 12));

      controller.setFocusedDay(DateTime(2026, 3, 31));
      controller.previousMonth();
      expect(controller.focusedDay, DateTime(2026, 2, 28, 12));
    });

    test('setFocusedDay keeps the focused day in the local-noon frame', () {
      controller.setFocusedDay(DateTime.utc(2026, 7, 1));

      expect(controller.focusedDay.isUtc, isFalse);
      expect(controller.focusedDay, DateTime(2026, 7, 1, 12));
    });

    test('clearAllData keeps the history when the store wipe fails', () async {
      final repository = ThrowingClearRepository()
        ..events = [WashEvent(date: DateTime(2026, 7, 2))];
      final failing = AppController(
        repository: repository,
        fileOperations: mockFileOps,
      );
      await Future<void>.delayed(Duration.zero);

      await expectLater(failing.clearAllData(), throwsA(isA<Exception>()));
      // The UI must not show an empty calendar over data that still exists.
      expect(failing.isWashDay(DateTime(2026, 7, 2)), isTrue);
    });

    test(
      'importData drops future dates instead of anchoring the prediction ahead',
      () async {
        final repository = MockDataRepository();
        final future = DateTime.now().add(const Duration(days: 30));
        final ops = MockFileOperations()
          ..importedEvents = [
            WashEvent(date: DateTime(2026, 7, 2)),
            WashEvent(date: future),
          ];
        final importing = AppController(
          repository: repository,
          fileOperations: ops,
          pickFile: () async => '/tmp/future.json',
        );
        await Future<void>.delayed(Duration.zero);

        expect(await importing.importData(), isTrue);
        expect(importing.selectedEvents, hasLength(1));
        expect(importing.isWashDay(future), isFalse);
        expect(repository.events, hasLength(1));
      },
    );

    test(
      'importData rejects a backup whose dates are all in the future',
      () async {
        final future = DateTime.now().add(const Duration(days: 30));
        final ops = MockFileOperations()
          ..importedEvents = [WashEvent(date: future)];
        final importing = AppController(
          repository: MockDataRepository(),
          fileOperations: ops,
          pickFile: () async => '/tmp/all_future.json',
        );
        await Future<void>.delayed(Duration.zero);

        await expectLater(importing.importData(), throwsA(isA<Exception>()));
        expect(importing.selectedEvents, isEmpty);
      },
    );

    test('importData rejects a backup with no usable dates', () async {
      final repository = MockDataRepository();
      final ops = MockFileOperations()..importedEvents = [];
      final importing = AppController(
        repository: repository,
        fileOperations: ops,
        pickFile: () async => '/tmp/empty.json',
      );
      await Future<void>.delayed(Duration.zero);
      importing.toggleWashDay(DateTime(2026, 7, 2));

      await expectLater(importing.importData(), throwsA(isA<Exception>()));
      // A failed restore must leave the existing history untouched.
      expect(importing.isWashDay(DateTime(2026, 7, 2)), isTrue);
    });

    test('predictedWashDates cannot mutate the cached prediction', () async {
      await Future<void>.delayed(Duration.zero);
      controller.toggleWashDay(DateTime(2026, 7, 2));

      final dates = controller.predictedWashDates;
      expect(dates, isNotEmpty);
      expect(() => dates.add(DateTime(2030)), throwsUnsupportedError);
    });

    test('duplicate days from storage collapse into one event', () async {
      final repository = MockDataRepository()
        ..events = [
          WashEvent(date: DateTime(2026, 7, 2, 8)),
          WashEvent(date: DateTime(2026, 7, 2, 20)),
          WashEvent(date: DateTime(2026, 7, 5)),
        ];
      final deduped = AppController(
        repository: repository,
        fileOperations: mockFileOps,
      );

      await Future<void>.delayed(Duration.zero);

      expect(deduped.selectedEvents, hasLength(2));
      expect(deduped.isWashDay(DateTime(2026, 7, 2)), isTrue);
      expect(deduped.totalWashes, 2);
    });

    test('enabling reminders asks for permission once and syncs', () async {
      final reminders = FakeReminderService();
      final withReminders = AppController(
        repository: MockDataRepository(),
        fileOperations: MockFileOperations(),
        reminderService: reminders,
      );
      await Future<void>.delayed(Duration.zero);
      reminders.syncCalls = 0;

      await withReminders.setRemindersEnabled(true);

      expect(reminders.permissionRequests, 1);
      expect(withReminders.remindersEnabled, isTrue);
      expect(reminders.syncCalls, 1);
      expect(reminders.lastEnabled, isTrue);

      // Turning it back off must not ask again.
      await withReminders.setRemindersEnabled(false);
      expect(reminders.permissionRequests, 1);
      expect(withReminders.remindersEnabled, isFalse);
      expect(reminders.lastEnabled, isFalse);
    });

    test(
      'toggling a wash day resyncs the reminder with the new prediction',
      () async {
        final reminders = FakeReminderService();
        final withReminders = AppController(
          repository: MockDataRepository(),
          fileOperations: MockFileOperations(),
          reminderService: reminders,
        );
        await Future<void>.delayed(Duration.zero);
        await withReminders.setRemindersEnabled(true);
        reminders.syncCalls = 0;

        withReminders.toggleWashDay(DateTime(2026, 7, 2));
        await Future<void>.delayed(Duration.zero);

        expect(reminders.syncCalls, greaterThanOrEqualTo(1));
        expect(reminders.lastNextWashDate, isNotNull);
      },
    );

    test(
      'changing the language republishes the reminder in the new language',
      () async {
        final reminders = FakeReminderService();
        final localized = AppController(
          repository: MockDataRepository(),
          fileOperations: MockFileOperations(),
          reminderService: reminders,
        );
        await Future<void>.delayed(Duration.zero);
        await localized.setRemindersEnabled(true);
        reminders.syncCalls = 0;
        final bodyBefore = reminders.lastBody;

        await localized.setLanguageCode('de');

        // The scheduled notification is composed at programming time, so
        // the language change must re-program it (audit finding A5). The
        // title is the app's name in every language, so the body is the
        // discriminating string.
        expect(reminders.syncCalls, greaterThanOrEqualTo(1));
        expect(
          reminders.lastTitle,
          AppLocalizations.stringFor('de', 'appTitle'),
        );
        expect(
          reminders.lastBody,
          AppLocalizations.stringFor('de', 'notifWashDayBody'),
        );
        expect(reminders.lastBody, isNot(bodyBefore));
      },
    );

    test('clearAllData resyncs the reminder with no prediction', () async {
      final reminders = FakeReminderService();
      final withReminders = AppController(
        repository: MockDataRepository(),
        fileOperations: MockFileOperations(),
        reminderService: reminders,
      );
      await Future<void>.delayed(Duration.zero);
      withReminders.toggleWashDay(DateTime(2026, 7, 2));
      await Future<void>.delayed(Duration.zero);

      await withReminders.clearAllData();

      expect(reminders.lastNextWashDateWasNull, isTrue);
    });

    test('cached prediction is invalidated when a wash day changes', () async {
      await Future<void>.delayed(Duration.zero);

      controller.toggleWashDay(DateTime(2026, 7, 2));
      final before = controller.predictedWashDates;

      controller.toggleWashDay(DateTime(2026, 7, 5));
      final after = controller.predictedWashDates;

      expect(identical(before, after), isFalse);
      expect(after, isNotEmpty);
      for (final date in after) {
        expect(date.isAfter(DateTime(2026, 7, 5, 12)), isTrue);
      }
      expect(controller.isPredictedWashDay(after.first), isTrue);
    });
  });
}
