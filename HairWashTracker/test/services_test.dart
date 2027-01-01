import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/domain/models/wash_event.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:hair_wash_tracker/data/services/file_operations_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

void main() {
  group('WashRepository Tests', () {
    late WashRepository repository;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repository = WashRepository();
    });

    test('loadWashEvents returns empty list initially', () async {
      final events = await repository.loadWashEvents();
      expect(events, isEmpty);
    });

    test(
      'saveWashEvents persists events and loadWashEvents retrieves them',
      () async {
        final initialEvents = [
          WashEvent(date: DateTime(2026, 7, 2)),
          WashEvent(date: DateTime(2026, 7, 5)),
        ];

        await repository.saveWashEvents(initialEvents);
        final loadedEvents = await repository.loadWashEvents();

        expect(loadedEvents.length, 2);
        expect(loadedEvents[0].date, DateTime(2026, 7, 2, 12, 0, 0));
        expect(loadedEvents[1].date, DateTime(2026, 7, 5, 12, 0, 0));
      },
    );

    test('saveWashEvents round-trips note and products', () async {
      final initialEvents = [
        WashEvent(
          date: DateTime(2026, 7, 2),
          note: 'Felt light',
          products: ['Shampoo', 'Hair mask'],
        ),
        WashEvent(date: DateTime(2026, 7, 5)),
      ];

      await repository.saveWashEvents(initialEvents);
      final loadedEvents = await repository.loadWashEvents();

      expect(loadedEvents.length, 2);
      expect(loadedEvents[0].note, 'Felt light');
      expect(loadedEvents[0].products, ['Shampoo', 'Hair mask']);
      // An event stored without details loads with none: the optional
      // fields need no migration for histories written before they existed.
      expect(loadedEvents[1].note, isNull);
      expect(loadedEvents[1].products, isEmpty);
    });

    test('clearWashEvents removes stored events', () async {
      final initialEvents = [WashEvent(date: DateTime(2026, 7, 2))];

      await repository.saveWashEvents(initialEvents);
      await repository.clearWashEvents();
      final loadedEvents = await repository.loadWashEvents();

      expect(loadedEvents, isEmpty);
    });

    test('clearWashEvents also removes the quarantined payload', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('wash_events', 'invalid_json_format');
      await repository.loadWashEvents();
      expect(prefs.getString('wash_events_quarantine'), isNotNull);

      await repository.clearWashEvents();

      expect(prefs.getString('wash_events'), isNull);
      expect(prefs.getString('wash_events_quarantine'), isNull);
    });

    test('loadWashEvents handles corrupt JSON gracefully', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('wash_events', 'invalid_json_format');

      final loadedEvents = await repository.loadWashEvents();
      expect(loadedEvents, isEmpty);
    });

    test('loadWashEvents quarantines a store that does not decode', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('wash_events', 'invalid_json_format');

      final loadedEvents = await repository.loadWashEvents();

      expect(loadedEvents, isEmpty);
      // The raw payload survives under the quarantine key, so the next save
      // overwriting 'wash_events' does not destroy the only copy.
      expect(prefs.getString('wash_events_quarantine'), 'invalid_json_format');
    });

    test('loadWashEvents quarantines JSON that is not a list', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('wash_events', '{"unexpected": "shape"}');

      final loadedEvents = await repository.loadWashEvents();

      expect(loadedEvents, isEmpty);
      expect(
        prefs.getString('wash_events_quarantine'),
        '{"unexpected": "shape"}',
      );
    });

    test(
      'quarantine keeps the first corrupt payload, not a later one',
      () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('wash_events', 'first_corruption');
        await repository.loadWashEvents();

        await prefs.setString('wash_events', 'second_corruption');
        await repository.loadWashEvents();

        expect(prefs.getString('wash_events_quarantine'), 'first_corruption');
      },
    );

    test('loadWashEvents keeps valid rows when one entry is corrupt', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'wash_events',
        '[{"date":"2026-07-02T12:00:00.000"},{"broken":true},{"date":"2026-07-05T12:00:00.000"}]',
      );

      final loadedEvents = await repository.loadWashEvents();
      // Losing one damaged row must not discard the whole history.
      expect(loadedEvents.map((e) => e.date), [
        DateTime(2026, 7, 2, 12),
        DateTime(2026, 7, 5, 12),
      ]);
    });

    test('loadWashEvents sees writes made by another isolate', () async {
      await repository.saveWashEvents([
        WashEvent(date: DateTime(2026, 7, 2, 12)),
      ]);

      // The widget's background callback rewrites the store from its own
      // isolate: at the platform level that is a store write this
      // isolate's cached preferences instance has not seen. The A3 resume
      // refresh only works if the load re-reads the store instead of
      // serving the cache (confirmed broken on hardware against 1.2.0).
      final store = SharedPreferencesStorePlatform.instance;
      final storedKey = (await store.getAll()).keys.single;
      final external = [
        WashEvent(date: DateTime(2026, 7, 2, 12)),
        WashEvent(date: DateTime(2026, 7, 9, 12)),
      ];
      await store.setValue(
        'String',
        storedKey,
        jsonEncode(external.map((e) => e.toJson()).toList()),
      );

      final loadedEvents = await repository.loadWashEvents();
      expect(loadedEvents.map((e) => e.date), [
        DateTime(2026, 7, 2, 12),
        DateTime(2026, 7, 9, 12),
      ]);
    });
  });

  group('WashEvent JSON Tests', () {
    test('toJson omits note and products when they carry nothing', () {
      final event = WashEvent.create(date: DateTime(2026, 7, 2));
      expect(event.toJson(), {'date': '2026-07-02T12:00:00.000'});
    });

    test('toJson includes note and products when present', () {
      final event = WashEvent.create(
        date: DateTime(2026, 7, 2),
        note: 'Felt light',
        products: ['Shampoo'],
      );
      expect(event.toJson(), {
        'date': '2026-07-02T12:00:00.000',
        'note': 'Felt light',
        'products': ['Shampoo'],
      });
    });

    test('blank and whitespace-only notes normalize to null', () {
      expect(
        WashEvent.create(date: DateTime(2026, 7, 2), note: '').note,
        isNull,
      );
      expect(
        WashEvent.create(date: DateTime(2026, 7, 2), note: '   ').note,
        isNull,
      );
      expect(
        WashEvent.create(date: DateTime(2026, 7, 2), note: '  ok  ').note,
        'ok',
      );
    });

    test('fromJson round-trips details and tolerates their absence', () {
      final withDetails = WashEvent.fromJson({
        'date': '2026-07-02T12:00:00.000',
        'note': 'Felt light',
        'products': ['Shampoo', 'Hair mask'],
      });
      expect(withDetails.note, 'Felt light');
      expect(withDetails.products, ['Shampoo', 'Hair mask']);

      final bare = WashEvent.fromJson({'date': '2026-07-02T12:00:00.000'});
      expect(bare.note, isNull);
      expect(bare.products, isEmpty);
    });

    test('fromJson keeps the date when the detail fields are corrupt', () {
      final event = WashEvent.fromJson({
        'date': '2026-07-02T12:00:00.000',
        'note': 42,
        'products': 'not-a-list',
      });
      expect(event.date, DateTime(2026, 7, 2, 12));
      expect(event.note, isNull);
      expect(event.products, isEmpty);

      final mixed = WashEvent.fromJson({
        'date': '2026-07-02T12:00:00.000',
        'products': ['Shampoo', 7, '  ', ' Hair mask '],
      });
      expect(mixed.products, ['Shampoo', 'Hair mask']);
    });

    test('toJson omits kind for a simple wash and writes it otherwise', () {
      final simple = WashEvent.create(date: DateTime(2026, 7, 2));
      expect(simple.kind, WashKind.simple);
      expect(simple.toJson(), {'date': '2026-07-02T12:00:00.000'});

      final mask = WashEvent.create(
        date: DateTime(2026, 7, 2),
        kind: WashKind.mask,
      );
      expect(mask.toJson(), {
        'date': '2026-07-02T12:00:00.000',
        'kind': 'mask',
      });

      final treatment = WashEvent.create(
        date: DateTime(2026, 7, 2),
        kind: WashKind.treatment,
      );
      expect(treatment.toJson()['kind'], 'treatment');
    });

    test('fromJson reads kind and defaults anything else to simple', () {
      expect(
        WashEvent.fromJson({'date': '2026-07-02T12:00:00.000', 'kind': 'mask'})
            .kind,
        WashKind.mask,
      );
      expect(
        WashEvent.fromJson({
          'date': '2026-07-02T12:00:00.000',
          'kind': 'treatment',
        }).isTreated,
        isTrue,
      );
      // Absent, unknown and corrupt values all land on simple and keep
      // the date: the kind is a detail, never the record itself.
      for (final raw in <Object?>[null, 'deep-conditioning', 3]) {
        final event = WashEvent.fromJson({
          'date': '2026-07-02T12:00:00.000',
          'kind': raw,
        });
        expect(event.kind, WashKind.simple);
        expect(event.date, DateTime(2026, 7, 2, 12));
      }
      expect(
        WashEvent.fromJson({'date': '2026-07-02T12:00:00.000'}).kind,
        WashKind.simple,
      );
    });

    test('products cannot be mutated from outside', () {
      final event = WashEvent.create(
        date: DateTime(2026, 7, 2),
        products: ['Shampoo'],
      );
      expect(() => event.products.add('Mask'), throwsUnsupportedError);
    });
  });

  group('FileOperationsService Serialization Tests', () {
    late FileOperationsService fileOps;

    setUp(() {
      fileOps = FileOperationsService();
    });

    test(
      'exportToJson writes a versioned envelope with ISO-8601 dates',
      () async {
        final events = [
          WashEvent.create(date: DateTime(2026, 7, 2)),
          WashEvent.create(date: DateTime(2026, 7, 8)),
        ];

        final payload = jsonDecode(
          await fileOps.exportToJson(events),
        ) as Map<String, dynamic>;

        expect(payload['format'], FileOperationsService.formatId);
        expect(payload['version'], FileOperationsService.backupVersion);
        expect(DateTime.tryParse(payload['exportedAt'] as String), isNotNull);
        expect(payload['events'], [
          {'date': '2026-07-02T12:00:00.000'},
          {'date': '2026-07-08T12:00:00.000'},
        ]);
      },
    );

    test('exportToJson writes version 2 and carries event details', () async {
      final events = [
        WashEvent.create(
          date: DateTime(2026, 7, 2),
          note: 'Felt light',
          products: ['Shampoo', 'Hair mask'],
        ),
        WashEvent.create(date: DateTime(2026, 7, 8)),
      ];

      final payload = jsonDecode(
        await fileOps.exportToJson(events),
      ) as Map<String, dynamic>;

      expect(payload['version'], 2);
      expect(payload['events'], [
        {
          'date': '2026-07-02T12:00:00.000',
          'note': 'Felt light',
          'products': ['Shampoo', 'Hair mask'],
        },
        {'date': '2026-07-08T12:00:00.000'},
      ]);
    });

    test(
      'importFromBackup restores details from a version 2 envelope',
      () async {
        final file = File('${Directory.systemTemp.path}/test_v2.json');
        await file.writeAsString(
          jsonEncode({
            'format': FileOperationsService.formatId,
            'version': 2,
            'events': [
              {
                'date': '2026-09-01T12:00:00.000',
                'note': 'Felt light',
                'products': ['Shampoo'],
              },
            ],
          }),
        );

        final imported = await fileOps.importFromBackup(file.path);
        expect(imported.single.note, 'Felt light');
        expect(imported.single.products, ['Shampoo']);

        await file.delete();
      },
    );

    test('importFromBackup still accepts a version 1 envelope', () async {
      final file = File('${Directory.systemTemp.path}/test_v1.json');
      await file.writeAsString(
        jsonEncode({
          'format': FileOperationsService.formatId,
          'version': 1,
          'events': [
            {'date': '2026-09-01T12:00:00.000'},
          ],
        }),
      );

      final imported = await fileOps.importFromBackup(file.path);
      expect(imported.single.date, DateTime(2026, 9, 1, 12));
      expect(imported.single.note, isNull);
      expect(imported.single.products, isEmpty);

      await file.delete();
    });

    test(
      'exportToJson output survives a full write and import round-trip',
      () async {
        final events = [
          WashEvent.create(date: DateTime(2026, 3, 29)),
          WashEvent.create(date: DateTime(2026, 10, 25)),
          WashEvent.create(date: DateTime(2026, 12, 31)),
        ];
        final file = File('${Directory.systemTemp.path}/test_roundtrip.json');
        await file.writeAsString(await fileOps.exportToJson(events));

        final imported = await fileOps.importFromBackup(file.path);

        expect(imported.map((e) => e.date), events.map((e) => e.date));
        await file.delete();
      },
    );

    test('importFromBackup accepts the 1.0.x bare JSON list', () async {
      final file = File('${Directory.systemTemp.path}/test_legacy_list.json');
      await file.writeAsString('[{"date": "2026-09-01T12:00:00.000"}]');

      final imported = await fileOps.importFromBackup(file.path);
      expect(imported.single.date, DateTime(2026, 9, 1, 12));

      await file.delete();
    });

    test('importFromBackup accepts the 1.0.x CSV export', () async {
      final file = File('${Directory.systemTemp.path}/test_legacy.csv');
      await file.writeAsString('Date\r\n2026-08-10\r\n2026-08-14\r\n');

      final imported = await fileOps.importFromBackup(file.path);
      expect(imported.map((e) => e.date), [
        DateTime(2026, 8, 10, 12),
        DateTime(2026, 8, 14, 12),
      ]);

      await file.delete();
    });

    test('importFromBackup keeps the first date of a headerless CSV', () async {
      final file = File('${Directory.systemTemp.path}/test_headerless.csv');
      await file.writeAsString('2026-08-10\r\n2026-08-14\r\n');

      final imported = await fileOps.importFromBackup(file.path);
      expect(imported.map((e) => e.date), [
        DateTime(2026, 8, 10, 12),
        DateTime(2026, 8, 14, 12),
      ]);

      await file.delete();
    });

    test('importFromBackup skips CSV rows that are not dates', () async {
      final file = File('${Directory.systemTemp.path}/test_malformed.csv');
      await file.writeAsString('Date\nnot-a-date\n2026-08-10\n');

      final imported = await fileOps.importFromBackup(file.path);
      expect(imported.single.date, DateTime(2026, 8, 10, 12));

      await file.delete();
    });

    test('importFromBackup skips invalid rows inside an envelope', () async {
      final file = File('${Directory.systemTemp.path}/test_partial.json');
      await file.writeAsString(
        jsonEncode({
          'format': FileOperationsService.formatId,
          'version': 1,
          'events': [
            {'date': '2026-09-01T12:00:00.000'},
            {'oops': 1},
          ],
        }),
      );

      final imported = await fileOps.importFromBackup(file.path);
      expect(imported.single.date, DateTime(2026, 9, 1, 12));

      await file.delete();
    });

    test('importFromBackup tolerates a byte-order mark', () async {
      final file = File('${Directory.systemTemp.path}/test_bom.json');
      await file.writeAsString('\uFEFF[{"date": "2026-09-01T12:00:00.000"}]');

      final imported = await fileOps.importFromBackup(file.path);
      expect(imported.single.date, DateTime(2026, 9, 1, 12));

      await file.delete();
    });

    test('importFromBackup rejects a foreign JSON file', () async {
      final file = File('${Directory.systemTemp.path}/test_foreign.json');
      await file.writeAsString('{"version": 1, "events": []}');

      await expectLater(
        fileOps.importFromBackup(file.path),
        throwsA(isA<FormatException>()),
      );

      await file.delete();
    });

    test('importFromBackup rejects a newer schema version', () async {
      final file = File('${Directory.systemTemp.path}/test_future.json');
      await file.writeAsString(
        jsonEncode({
          'format': FileOperationsService.formatId,
          'version': FileOperationsService.backupVersion + 1,
          'events': <dynamic>[],
        }),
      );

      await expectLater(
        fileOps.importFromBackup(file.path),
        throwsA(isA<FormatException>()),
      );

      await file.delete();
    });

    test('importFromBackup rejects an envelope without a version', () async {
      final file = File('${Directory.systemTemp.path}/test_noversion.json');
      await file.writeAsString(
        jsonEncode({
          'format': FileOperationsService.formatId,
          'events': <dynamic>[],
        }),
      );

      await expectLater(
        fileOps.importFromBackup(file.path),
        throwsA(isA<FormatException>()),
      );

      await file.delete();
    });

    test('importFromBackup rejects an empty file', () async {
      final file = File('${Directory.systemTemp.path}/test_empty.json');
      await file.writeAsString('   \n');

      await expectLater(
        fileOps.importFromBackup(file.path),
        throwsA(isA<FormatException>()),
      );

      await file.delete();
    });

    test('importFromBackup fails on a missing file', () async {
      await expectLater(
        fileOps.importFromBackup('${Directory.systemTemp.path}/missing.json'),
        throwsA(isA<Exception>()),
      );
    });

    test('shareFile keeps the exported copy for the receiver', () async {
      String? sharedPath;
      final ops = FileOperationsService(
        share: (files, text) async {
          sharedPath = files.single.path;
        },
      );

      await ops.shareFile('{}', 'kept_copy.json');

      // The share future resolves when the sheet is dispatched, not when
      // the receiving app reads the file, so the copy must outlive the
      // call (audit finding A6).
      expect(sharedPath, isNotNull);
      expect(File(sharedPath!).existsSync(), isTrue);
      expect(sharedPath, contains('hair_wash_tracker_exports'));
      await File(sharedPath!).delete();
    });

    test('shareFile keeps the exported copy when sharing fails', () async {
      String? attemptedPath;
      final ops = FileOperationsService(
        share: (files, text) async {
          attemptedPath = files.single.path;
          throw Exception('share failed');
        },
      );

      await expectLater(
        ops.shareFile('{}', 'kept_on_failure.json'),
        throwsA(isA<Exception>()),
      );

      expect(attemptedPath, isNotNull);
      expect(File(attemptedPath!).existsSync(), isTrue);
      await File(attemptedPath!).delete();
    });

    test('shareFile sweeps export copies older than a day', () async {
      final exportsDir = Directory(
        '${Directory.systemTemp.path}/hair_wash_tracker_exports',
      );
      await exportsDir.create(recursive: true);
      final stale = File('${exportsDir.path}/stale.json');
      await stale.writeAsString('{}');
      await stale.setLastModified(
        DateTime.now().subtract(const Duration(days: 2)),
      );
      final ops = FileOperationsService(share: (files, text) async {});

      await ops.shareFile('{}', 'fresh.json');

      expect(stale.existsSync(), isFalse);
      final fresh = File('${exportsDir.path}/fresh.json');
      expect(fresh.existsSync(), isTrue);
      await fresh.delete();
    });
  });
}
