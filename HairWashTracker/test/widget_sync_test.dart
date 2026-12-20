import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';
import 'package:hair_wash_tracker/models/wash_event.dart';
import 'package:hair_wash_tracker/providers/app_controller.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:hair_wash_tracker/data/services/file_operations_service.dart';
import 'package:hair_wash_tracker/data/services/shortcut_service.dart';
import 'package:hair_wash_tracker/data/services/widget_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records widget publications instead of touching the plugin channel.
class FakeWidgetGateway implements WidgetGateway {
  Map<String, Object?>? lastSaved;
  int saveCalls = 0;
  int updateCalls = 0;

  @override
  Future<void> saveData(Map<String, Object?> values) async {
    saveCalls++;
    lastSaved = values;
  }

  @override
  Future<void> requestUpdate() async {
    updateCalls++;
  }
}

/// Records controller-driven widget syncs.
class FakeWidgetSyncService implements IWidgetSyncService {
  int syncCalls = 0;
  List<WashEvent>? lastEvents;

  /// When set, [syncWidget] waits for it, holding the controller's
  /// initial load in its post-initialized phase.
  Completer<void>? syncGate;

  /// Completed when [syncWidget] is entered, so a test can act while
  /// the load is provably parked in the gated sync.
  final Completer<void> syncEntered = Completer<void>();

  @override
  Future<void> syncWidget({
    required List<WashEvent> events,
    required String Function(String key) tr,
    DateTime? now,
  }) async {
    syncCalls++;
    lastEvents = List.of(events);
    if (!syncEntered.isCompleted) syncEntered.complete();
    await syncGate?.future;
  }
}

/// Captures the shortcut handler so tests can fire activations directly.
class FakeShortcutService implements IShortcutService {
  void Function(String type)? handler;
  String? publishedTitle;

  /// The launch action the platform still holds, reported when the
  /// controller asks it to repeat the launch-action read.
  String? launchAction;
  int recoverCalls = 0;

  @override
  void initialize(void Function(String type) onAction) {
    handler = onAction;
  }

  @override
  void recoverLaunchAction() {
    recoverCalls++;
    final action = launchAction;
    if (action != null) handler?.call(action);
  }

  @override
  void setWashTodayTitle(String washTodayTitle) {
    publishedTitle = washTodayTitle;
  }
}

/// In-memory repository; the load can be gated on a [Completer] to hold
/// the controller's initial load open while a shortcut action arrives.
class FakeRepository implements WashRepository {
  List<WashEvent> events;
  Completer<void>? loadGate;

  FakeRepository(this.events);

  @override
  Future<List<WashEvent>> loadWashEvents() async {
    await loadGate?.future;
    return List.of(events);
  }

  @override
  Future<void> saveWashEvents(List<WashEvent> events) async {
    this.events = List.of(events);
  }

  @override
  Future<void> clearWashEvents() async {
    events = [];
  }
}

class FakeFileOperations implements IFileOperations {
  @override
  Future<String> exportToJson(List<WashEvent> events) async => '{}';

  @override
  Future<List<WashEvent>> importFromBackup(String filePath) async => [];

  @override
  Future<void> shareFile(String content, String filename) async {}
}

String _en(String key) => AppLocalizations.stringFor('en', key);

/// Noon-anchored day [offset] days from today, matching stored events.
DateTime _day(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset, 12);
}

WashEvent _wash(int offset) => WashEvent(date: _day(offset));

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('computeWidgetSnapshot', () {
    test(
      'empty history publishes the no-washes state and clears the dates',
      () {
        final snapshot = computeWidgetSnapshot(
          const [],
          now: DateTime.now(),
          tr: _en,
        );

        expect(snapshot.lastWashDate, isNull);
        expect(snapshot.nextWashDate, isNull);
        expect(snapshot.washedToday, isFalse);
        expect(snapshot.data['last_wash_iso'], isNull);
        expect(snapshot.data['next_wash_iso'], isNull);
        expect(snapshot.data['last_wash_label'], 'No washes yet');
        expect(snapshot.data['next_wash_label'], 'Keep logging washes');
        expect(snapshot.data['washed_today'], isFalse);
      },
    );

    test('a three-day rhythm predicts the next wash three days out', () {
      final events = [_wash(-9), _wash(-6), _wash(-3), _wash(0)];

      final snapshot = computeWidgetSnapshot(
        events,
        now: DateTime.now(),
        tr: _en,
      );

      expect(snapshot.washedToday, isTrue);
      expect(snapshot.data['last_wash_label'], 'Today');
      expect(snapshot.nextWashDate, _day(3));
      expect(snapshot.data['next_wash_label'], 'In 3 days');
      expect(snapshot.data['next_wash_iso'], _day(3).toIso8601String());
      // The provider's periodic refresh re-derives counts from the raw
      // dates and these localized templates.
      expect(snapshot.data['days_ago_template'], '{days} days ago');
      expect(snapshot.data['in_days_template'], 'In {days} days');
      expect(snapshot.data['wash_today_text'], 'Wash today');
      expect(snapshot.data['washed_today_text'], 'Washed today');
    });

    test('last wash three days ago with the next wash due today', () {
      final events = [_wash(-12), _wash(-9), _wash(-6), _wash(-3)];

      final snapshot = computeWidgetSnapshot(
        events,
        now: DateTime.now(),
        tr: _en,
      );

      expect(snapshot.washedToday, isFalse);
      expect(snapshot.data['last_wash_label'], '3 days ago');
      expect(snapshot.nextWashDate, _day(0));
      expect(snapshot.data['next_wash_label'], 'Today');
    });

    test('last wash yesterday reads as yesterday', () {
      final events = [_wash(-10), _wash(-7), _wash(-4), _wash(-1)];

      final snapshot = computeWidgetSnapshot(
        events,
        now: DateTime.now(),
        tr: _en,
      );

      expect(snapshot.data['last_wash_label'], 'Yesterday');
      expect(snapshot.nextWashDate, _day(2));
      expect(snapshot.data['next_wash_label'], 'In 2 days');
    });

    test('next wash tomorrow reads as tomorrow', () {
      final events = [_wash(-11), _wash(-8), _wash(-5), _wash(-2)];

      final snapshot = computeWidgetSnapshot(
        events,
        now: DateTime.now(),
        tr: _en,
      );

      expect(snapshot.data['last_wash_label'], '2 days ago');
      expect(snapshot.nextWashDate, _day(1));
      expect(snapshot.data['next_wash_label'], 'Tomorrow');
    });

    test('labels follow the language of the lookup', () {
      final snapshot = computeWidgetSnapshot(
        [_wash(-3)],
        now: DateTime.now(),
        tr: (key) => AppLocalizations.stringFor('es', key),
      );

      expect(snapshot.data['last_wash_label'], 'Hace 3 días');
      expect(snapshot.data['label_last_wash'], 'Último lavado');
    });
  });

  group('toggledWashEvents', () {
    test('adds today when it is not a wash day yet', () {
      final events = [_wash(-3)];

      final toggled = toggledWashEvents(events, now: DateTime.now());

      expect(toggled.length, 2);
      expect(toggled.any((e) => e.dayKey == dayKeyOf(DateTime.now())), isTrue);
      // The input list is left untouched.
      expect(events.length, 1);
    });

    test('removes today (with its details) when it already is a wash day', () {
      final today = DateTime.now();
      final events = [
        _wash(-3),
        WashEvent(date: today, note: 'Mask day', products: ['Mask']),
      ];

      final toggled = toggledWashEvents(events, now: today);

      expect(toggled.length, 1);
      expect(toggled.single.dayKey, dayKeyOf(_day(-3)));
    });
  });

  group('WidgetSyncService', () {
    test(
      'publishes the snapshot through the gateway and requests an update',
      () async {
        final gateway = FakeWidgetGateway();
        final service = WidgetSyncService(gateway: gateway);

        await service.syncWidget(events: [_wash(0)], tr: _en);

        expect(gateway.saveCalls, 1);
        expect(gateway.updateCalls, 1);
        expect(gateway.lastSaved?['washed_today'], isTrue);
      },
    );
  });

  group('toggleWashTodayViaRepository', () {
    test('toggles today in the store and republishes the widget', () async {
      final repository = FakeRepository([_wash(-2)]);
      final gateway = FakeWidgetGateway();
      final service = WidgetSyncService(gateway: gateway);

      await toggleWashTodayViaRepository(
        repository: repository,
        widgetSync: service,
        languageCode: 'en',
      );

      final todayKey = dayKeyOf(DateTime.now());
      expect(repository.events.any((e) => e.dayKey == todayKey), isTrue);
      expect(gateway.lastSaved?['washed_today'], isTrue);
      expect(gateway.updateCalls, 1);

      await toggleWashTodayViaRepository(
        repository: repository,
        widgetSync: service,
        languageCode: 'en',
      );

      expect(repository.events.any((e) => e.dayKey == todayKey), isFalse);
      expect(gateway.lastSaved?['washed_today'], isFalse);
    });

    test('publishes widget texts in the requested language', () async {
      final repository = FakeRepository([]);
      final gateway = FakeWidgetGateway();

      await toggleWashTodayViaRepository(
        repository: repository,
        widgetSync: WidgetSyncService(gateway: gateway),
        languageCode: 'es',
      );

      expect(gateway.lastSaved?['last_wash_label'], 'Hoy');
      expect(gateway.lastSaved?['wash_today_text'], 'Lavar hoy');
    });
  });

  group('AppController widget and shortcut wiring', () {
    test('widget syncs on the initial load and on every toggle', () async {
      final widgetSync = FakeWidgetSyncService();
      final controller = AppController(
        repository: FakeRepository([_wash(-1)]),
        fileOperations: FakeFileOperations(),
        widgetSyncService: widgetSync,
      );
      await Future<void>.delayed(Duration.zero);

      expect(widgetSync.syncCalls, 1);
      expect(widgetSync.lastEvents?.length, 1);

      controller.toggleWashDay(DateTime.now());
      // toggleWashDay fires the sync unawaited; let it land.
      await Future<void>.delayed(Duration.zero);
      expect(widgetSync.syncCalls, 2);
      expect(widgetSync.lastEvents?.length, 2);
      controller.dispose();
    });

    test(
      'shortcut title is published after load and its action toggles today',
      () async {
        final shortcuts = FakeShortcutService();
        final controller = AppController(
          repository: FakeRepository([]),
          fileOperations: FakeFileOperations(),
          shortcutService: shortcuts,
        );
        await Future<void>.delayed(Duration.zero);

        expect(shortcuts.publishedTitle, 'Wash today');
        expect(shortcuts.handler, isNotNull);

        shortcuts.handler!(IShortcutService.washTodayType);
        expect(controller.isWashDay(DateTime.now()), isTrue);

        // Unknown shortcut types are not the wash toggle.
        shortcuts.handler!('something_else');
        expect(controller.isWashDay(DateTime.now()), isTrue);
        controller.dispose();
      },
    );

    test('a shortcut action around a failed initial load is dropped, never queued forever', () async {
      final gate = Completer<void>();
      final repository = _ThrowingLoadRepository()..loadGate = gate;
      final shortcuts = FakeShortcutService();
      final controller = AppController(
        repository: repository,
        fileOperations: FakeFileOperations(),
        shortcutService: shortcuts,
      );

      // The tap arrives while the doomed load is still running and is
      // queued as usual; the failure must drop it, not hold it in a
      // queue that can never drain (audit finding A9).
      shortcuts.handler!(IShortcutService.washTodayType);
      gate.complete();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(controller.selectedEvents, isEmpty);
      expect(controller.isWashDay(DateTime.now()), isFalse);

      // A later tap in the same session is dropped on arrival too.
      shortcuts.handler!(IShortcutService.washTodayType);
      await Future<void>.delayed(Duration.zero);
      expect(controller.selectedEvents, isEmpty);
      expect(controller.isWashDay(DateTime.now()), isFalse);
      controller.dispose();
    });

    test(
      'an action delivered during the initial load is queued and applied',
      () async {
        final gate = Completer<void>();
        final repository = FakeRepository([_wash(-4)])..loadGate = gate;
        final shortcuts = FakeShortcutService();
        final controller = AppController(
          repository: repository,
          fileOperations: FakeFileOperations(),
          shortcutService: shortcuts,
        );

        // The platform delivers the cold-start action as soon as the handler
        // is registered, while the load is still gated: nothing may toggle
        // against the not-yet-loaded state.
        shortcuts.handler!(IShortcutService.washTodayType);
        await Future<void>.delayed(Duration.zero);
        expect(controller.selectedEvents, isEmpty);
        expect(controller.isWashDay(DateTime.now()), isFalse);

        gate.complete();
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        // After the load, the queued action lands on the loaded history.
        expect(controller.selectedEvents.length, 2);
        expect(controller.isWashDay(DateTime.now()), isTrue);
        expect(controller.isWashDay(_day(-4)), isTrue);
        controller.dispose();
      },
    );

    test(
      'a launch action the startup delivery missed is recovered after load',
      () async {
        // The safety-net case: no delivery ever reached the handler, yet
        // the platform still holds the launch action. The end-of-load
        // recovery asks again and the wash lands on the loaded history.
        final shortcuts = FakeShortcutService()
          ..launchAction = IShortcutService.washTodayType;
        final controller = AppController(
          repository: FakeRepository([_wash(-4)]),
          fileOperations: FakeFileOperations(),
          shortcutService: shortcuts,
        );
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(shortcuts.recoverCalls, 1);
        expect(controller.selectedEvents.length, 2);
        expect(controller.isWashDay(DateTime.now()), isTrue);
        expect(controller.isWashDay(_day(-4)), isTrue);
        controller.dispose();
      },
    );

    test(
      'the recovery never double-applies a delivered launch action',
      () async {
        final gate = Completer<void>();
        final repository = FakeRepository([_wash(-4)])..loadGate = gate;
        final shortcuts = FakeShortcutService()
          ..launchAction = IShortcutService.washTodayType;
        final controller = AppController(
          repository: repository,
          fileOperations: FakeFileOperations(),
          shortcutService: shortcuts,
        );

        // This launch WAS delivered during the load and queued; the platform
        // still holding the action must not toggle today back off.
        shortcuts.handler!(IShortcutService.washTodayType);
        gate.complete();
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(shortcuts.recoverCalls, 0);
        expect(controller.selectedEvents.length, 2);
        expect(controller.isWashDay(DateTime.now()), isTrue);
        controller.dispose();
      },
    );

    test(
      'a launch action delivered twice during startup applies once',
      () async {
        // The cold-start failure traced on hardware against 1.2.1: the
        // platform delivered the launch action twice, ~120 ms apart —
        // once during the load (queued) and once after the state flipped
        // to initialized but before the load's tail finished (applied at
        // once). The queued application then toggled today back off and
        // the wash was lost. The widget sync gate holds the load in
        // exactly that window.
        final loadGate = Completer<void>();
        final syncGate = Completer<void>();
        final widgetSync = FakeWidgetSyncService()..syncGate = syncGate;
        final repository = FakeRepository([_wash(-4)])..loadGate = loadGate;
        final shortcuts = FakeShortcutService();
        final controller = AppController(
          repository: repository,
          fileOperations: FakeFileOperations(),
          shortcutService: shortcuts,
          widgetSyncService: widgetSync,
        );

        shortcuts.handler!(IShortcutService.washTodayType);
        loadGate.complete();
        // The widget sync is only entered after the state flips to
        // initialized, so the load is now provably parked mid-tail.
        await widgetSync.syncEntered.future;

        // Initialized, but the load has not finished: the duplicate
        // delivery of the same launch arrives here.
        shortcuts.handler!(IShortcutService.washTodayType);
        syncGate.complete();
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(controller.selectedEvents.length, 2);
        expect(controller.isWashDay(DateTime.now()), isTrue);
        expect(controller.isWashDay(_day(-4)), isTrue);
        controller.dispose();
      },
    );

    test('no recovery is attempted after a failed initial load', () async {
      final gate = Completer<void>();
      final repository = _ThrowingLoadRepository()..loadGate = gate;
      final shortcuts = FakeShortcutService()
        ..launchAction = IShortcutService.washTodayType;
      final controller = AppController(
        repository: repository,
        fileOperations: FakeFileOperations(),
        shortcutService: shortcuts,
      );
      gate.complete();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(shortcuts.recoverCalls, 0);
      expect(controller.selectedEvents, isEmpty);
      expect(controller.isWashDay(DateTime.now()), isFalse);
      controller.dispose();
    });
  });
}

/// A repository whose load can be gated and always fails, as a corrupt
/// store or a platform error would leave it.
class _ThrowingLoadRepository implements WashRepository {
  Completer<void>? loadGate;

  @override
  Future<List<WashEvent>> loadWashEvents() async {
    await loadGate?.future;
    throw Exception('store load failed');
  }

  @override
  Future<void> saveWashEvents(List<WashEvent> events) async {}

  @override
  Future<void> clearWashEvents() async {}
}
