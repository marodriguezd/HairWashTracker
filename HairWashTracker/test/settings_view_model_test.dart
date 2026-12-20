import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/features/settings/settings_view_model.dart';
import 'package:hair_wash_tracker/features/stats/stats_view_model.dart';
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

/// Wires a history owner and a settings ViewModel around shared fakes,
/// exactly as the composition root in main.dart wires them: the settings
/// feature writes through the repository and asks the owner to reload
/// the history or re-derive the reminder through the two callbacks.
(SettingsViewModel, AppController) _rig({
  required WashRepository repository,
  required IFileOperations fileOperations,
  IReminderService? reminderService,
  FilePickerCallback? pickFile,
}) {
  final controller = AppController(
    repository: repository,
    reminderService: reminderService,
  );
  final settings = SettingsViewModel(
    repository: repository,
    fileOperations: fileOperations,
    appViewModel: controller.appViewModel,
    reminderService: reminderService,
    pickFile: pickFile,
    onHistoryChanged: controller.refreshEventsFromStorage,
    onReminderSettingsChanged: controller.resyncReminder,
  );
  return (settings, controller);
}

void main() {
  // Ensure SharedPreferences is mocked since the preferences repository
  // reads through SharedPreferences.getInstance().
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SettingsViewModel Tests', () {
    late MockDataRepository mockRepository;
    late MockFileOperations mockFileOps;

    setUp(() {
      mockRepository = MockDataRepository();
      mockFileOps = MockFileOperations();
    });

    test('clearAllData clears state and repository', () async {
      final (settings, controller) = _rig(
        repository: mockRepository,
        fileOperations: mockFileOps,
      );
      await Future<void>.delayed(Duration.zero);
      controller.toggleWashDay(DateTime(2026, 7, 2));

      await settings.clearAllData();
      expect(controller.selectedEvents, isEmpty);
      expect(mockRepository.clearCalled, isTrue);
    });

    test('exportData shares a dated .json backup', () async {
      final (settings, _) = _rig(
        repository: mockRepository,
        fileOperations: mockFileOps,
      );

      await settings.exportData();

      expect(mockFileOps.shareCalled, isTrue);
      expect(
        mockFileOps.sharedFilename,
        startsWith('hair_wash_tracker_backup_'),
      );
      expect(mockFileOps.sharedFilename, endsWith('.json'));
    });

    test('importData reports a cancelled picker without importing', () async {
      final repository = MockDataRepository();
      final ops = MockFileOperations();
      final (settings, controller) = _rig(
        repository: repository,
        fileOperations: ops,
        pickFile: () async => null,
      );
      await Future<void>.delayed(Duration.zero);

      expect(await settings.importData(), isFalse);
      expect(ops.importCalled, isFalse);
      expect(controller.selectedEvents, isEmpty);
    });

    test('importData restores a 1.0.x .csv copy', () async {
      final ops = MockFileOperations();
      final (settings, controller) = _rig(
        repository: MockDataRepository(),
        fileOperations: ops,
        pickFile: () async => '/tmp/legacy_backup.csv',
      );
      await Future<void>.delayed(Duration.zero);

      expect(await settings.importData(), isTrue);
      expect(ops.importCalled, isTrue);
      expect(controller.selectedEvents, hasLength(1));
    });

    test('importData imports the picked file and returns true', () async {
      final repository = MockDataRepository();
      final ops = MockFileOperations();
      final (settings, controller) = _rig(
        repository: repository,
        fileOperations: ops,
        pickFile: () async => '/tmp/backup.json',
      );
      await Future<void>.delayed(Duration.zero);

      expect(await settings.importData(), isTrue);
      expect(ops.importCalled, isTrue);
      expect(controller.selectedEvents, hasLength(1));
      expect(
        StatsViewModel(
          history: controller.history,
          appViewModel: controller.appViewModel,
        ).totalWashes,
        1,
      );
    });

    test('clearAllData keeps the history when the store wipe fails', () async {
      final repository = ThrowingClearRepository()
        ..events = [WashEvent(date: DateTime(2026, 7, 2))];
      final (settings, controller) = _rig(
        repository: repository,
        fileOperations: mockFileOps,
      );
      await Future<void>.delayed(Duration.zero);

      await expectLater(settings.clearAllData(), throwsA(isA<Exception>()));
      // The UI must not show an empty calendar over data that still exists.
      expect(controller.isWashDay(DateTime(2026, 7, 2)), isTrue);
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
        final (settings, controller) = _rig(
          repository: repository,
          fileOperations: ops,
          pickFile: () async => '/tmp/future.json',
        );
        await Future<void>.delayed(Duration.zero);

        expect(await settings.importData(), isTrue);
        expect(controller.selectedEvents, hasLength(1));
        expect(controller.isWashDay(future), isFalse);
        expect(repository.events, hasLength(1));
      },
    );

    test(
      'importData rejects a backup whose dates are all in the future',
      () async {
        final future = DateTime.now().add(const Duration(days: 30));
        final ops = MockFileOperations()
          ..importedEvents = [WashEvent(date: future)];
        final (settings, controller) = _rig(
          repository: MockDataRepository(),
          fileOperations: ops,
          pickFile: () async => '/tmp/all_future.json',
        );
        await Future<void>.delayed(Duration.zero);

        await expectLater(settings.importData(), throwsA(isA<Exception>()));
        expect(controller.selectedEvents, isEmpty);
      },
    );

    test('importData rejects a backup with no usable dates', () async {
      final repository = MockDataRepository();
      final ops = MockFileOperations()..importedEvents = [];
      final (settings, controller) = _rig(
        repository: repository,
        fileOperations: ops,
        pickFile: () async => '/tmp/empty.json',
      );
      await Future<void>.delayed(Duration.zero);
      controller.toggleWashDay(DateTime(2026, 7, 2));

      await expectLater(settings.importData(), throwsA(isA<Exception>()));
      // A failed restore must leave the existing history untouched.
      expect(controller.isWashDay(DateTime(2026, 7, 2)), isTrue);
    });

    test('enabling reminders asks for permission once and syncs', () async {
      final reminders = FakeReminderService();
      final (settings, _) = _rig(
        repository: MockDataRepository(),
        fileOperations: MockFileOperations(),
        reminderService: reminders,
      );
      await Future<void>.delayed(Duration.zero);
      reminders.syncCalls = 0;

      await settings.setRemindersEnabled(true);

      expect(reminders.permissionRequests, 1);
      expect(settings.remindersEnabled, isTrue);
      expect(reminders.syncCalls, 1);
      expect(reminders.lastEnabled, isTrue);

      // Turning it back off must not ask again.
      await settings.setRemindersEnabled(false);
      expect(reminders.permissionRequests, 1);
      expect(settings.remindersEnabled, isFalse);
      expect(reminders.lastEnabled, isFalse);
    });

    test('clearAllData resyncs the reminder with no prediction', () async {
      final reminders = FakeReminderService();
      final (settings, controller) = _rig(
        repository: MockDataRepository(),
        fileOperations: MockFileOperations(),
        reminderService: reminders,
      );
      await Future<void>.delayed(Duration.zero);
      controller.toggleWashDay(DateTime(2026, 7, 2));
      await Future<void>.delayed(Duration.zero);

      await settings.clearAllData();

      expect(reminders.lastNextWashDateWasNull, isTrue);
    });
  });
}
