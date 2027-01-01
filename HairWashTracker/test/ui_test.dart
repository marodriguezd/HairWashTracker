import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/app/app_view_model.dart';
import 'package:hair_wash_tracker/features/settings/settings_view_model.dart';
import 'package:hair_wash_tracker/features/stats/stats_view_model.dart';
import 'package:hair_wash_tracker/domain/models/wash_event.dart';
import 'package:hair_wash_tracker/features/home/home_view_model.dart';
import 'package:hair_wash_tracker/l10n/app_language.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';
import 'package:hair_wash_tracker/data/wash_history.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:hair_wash_tracker/data/services/file_operations_service.dart';
import 'package:hair_wash_tracker/features/home/home_page.dart';
import 'package:hair_wash_tracker/features/stats/stats_page.dart';
import 'package:hair_wash_tracker/core/widgets/confirmation_dialog.dart';
import 'package:hair_wash_tracker/features/settings/data_management_sheet.dart';
import 'package:hair_wash_tracker/features/home/wash_day_editor_sheet.dart';
import 'package:hair_wash_tracker/features/home/calendar_widget.dart';
import 'package:hair_wash_tracker/features/stats/interval_chart.dart';
import 'package:hair_wash_tracker/core/widgets/empty_state.dart';
import 'package:hair_wash_tracker/features/stats/monthly_washes_widget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeDataRepository implements WashRepository {
  List<WashEvent> events = [];
  bool clearCalled = false;

  @override
  Future<List<WashEvent>> loadWashEvents() async => events;

  @override
  Future<void> saveWashEvents(List<WashEvent> newEvents) async {
    events = List.from(newEvents);
  }

  @override
  Future<void> clearWashEvents() async {
    clearCalled = true;
    events.clear();
  }
}

class FakeFileOperations implements IFileOperations {
  bool exportCalled = false;
  bool shareCalled = false;

  @override
  Future<String> exportToJson(List<WashEvent> events) async {
    exportCalled = true;
    return '{"format":"hair-wash-tracker","version":1,"events":[]}';
  }

  @override
  Future<List<WashEvent>> importFromBackup(String filePath) async => [];

  @override
  Future<void> shareFile(String content, String filename) async {
    shareCalled = true;
  }
}

/// Builds the stats ViewModel the composition root would build for
/// [home], over the home ViewModel's own history store and shell.
StatsViewModel _statsFor(HomeViewModel home) {
  return StatsViewModel(history: home.history, appViewModel: home.appViewModel);
}

/// Builds the settings ViewModel the composition root would build for
/// [home], over throwaway fakes: enough for the settings page and
/// the data sheet to render. Tests that drive their actions pass their
/// own, wired to the fakes they assert on.
SettingsViewModel _settingsFor(HomeViewModel home) {
  return SettingsViewModel(
    repository: FakeDataRepository(),
    fileOperations: FakeFileOperations(),
    appViewModel: home.appViewModel,
    onHistoryChanged: home.refreshEventsFromStorage,
    onReminderSettingsChanged: home.resyncReminder,
  );
}

Widget createTestApp({
  required HomeViewModel home,
  SettingsViewModel? settingsViewModel,
  Widget? child,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<HomeViewModel>.value(value: home),
      ChangeNotifierProvider<WashHistory>.value(value: home.history),
      ChangeNotifierProvider<AppViewModel>.value(value: home.appViewModel),
      ChangeNotifierProvider<SettingsViewModel>.value(
        value: settingsViewModel ?? _settingsFor(home),
      ),
      ChangeNotifierProvider<StatsViewModel>.value(value: _statsFor(home)),
    ],
    // The pages resolve their strings through the generated
    // localizations, so the harness wires the delegates and the locale
    // exactly like the composition root in main.dart does; without
    // them the lookups would have nothing to resolve against.
    child: MaterialApp(
      locale: home.appViewModel.flutterLocale,
      localizationsDelegates: [
        ...GlobalMaterialLocalizations.delegates,
        AppLocalizations.delegate,
      ],
      supportedLocales: AppLanguage.supported.map((l) => l.locale).toList(),
      home: child ?? const HomePage(),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Widget and UI Tests', () {
    late FakeDataRepository repository;
    late FakeFileOperations fileOps;
    late HomeViewModel home;
    late SettingsViewModel settingsViewModel;

    setUp(() {
      repository = FakeDataRepository();
      fileOps = FakeFileOperations();
      home = HomeViewModel(repository: repository);
      settingsViewModel = SettingsViewModel(
        repository: repository,
        fileOperations: fileOps,
        appViewModel: home.appViewModel,
        onHistoryChanged: home.refreshEventsFromStorage,
        onReminderSettingsChanged: home.resyncReminder,
      );
    });

    testWidgets(
      'HomePage displays AppBar, Calendar, and adaptive navigation with 3 items',
      (tester) async {
        await tester.pumpWidget(createTestApp(home: home));
        await tester.pumpAndSettle();

        expect(find.text('Hair Wash Tracker'), findsOneWidget);
        final hasNavBar = find.byType(NavigationBar).evaluate().isNotEmpty;
        final hasNavRail = find.byType(NavigationRail).evaluate().isNotEmpty;
        expect(hasNavBar || hasNavRail, isTrue);
        expect(find.text('Calendar'), findsOneWidget);
        expect(find.text('Stats'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
        expect(find.byType(MonthlyWashesWidget), findsOneWidget);
      },
    );

    testWidgets('Tapping Stats destination switches to Statistics page', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp(home: home));
      await tester.pumpAndSettle();

      // Tap on Stats tab
      await tester.tap(find.byIcon(Icons.bar_chart_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Statistics'), findsOneWidget);
      // Empty state shown because totalWashes == 0
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No Washes Yet'), findsOneWidget);
    });

    testWidgets('Tapping Settings destination switches to Settings screen', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp(home: home));
      await tester.pumpAndSettle();

      // Tap on Settings tab in NavigationBar
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Auto'), findsOneWidget);
      expect(find.text('Accent color'), findsOneWidget);
    });

    testWidgets(
      'Settings shows the reminders switch and time row when enabled',
      (tester) async {
        await tester.pumpWidget(
          createTestApp(home: home, settingsViewModel: settingsViewModel),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('Reminders'), 100.0);
        await tester.pumpAndSettle();
        expect(find.byType(Switch), findsOneWidget);
        // The time row only exists once reminders are on.
        expect(find.text('Reminder time'), findsNothing);

        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(settingsViewModel.remindersEnabled, isTrue);
        expect(find.text('Reminder time'), findsOneWidget);
      },
    );

    testWidgets('Data management icon in AppBar opens DataManagementSheet', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestApp(home: home, settingsViewModel: settingsViewModel),
      );
      await tester.pumpAndSettle();

      final folderIcon = find.byIcon(Icons.folder_outlined);
      expect(folderIcon, findsOneWidget);

      await tester.tap(folderIcon);
      await tester.pumpAndSettle();

      expect(find.byType(DataManagementSheet), findsOneWidget);
      expect(find.text('Data Management'), findsOneWidget);
      expect(find.text('Export backup (JSON)'), findsOneWidget);
      expect(find.text('Import backup (JSON or CSV)'), findsOneWidget);
      expect(find.text('Clear all data'), findsOneWidget);
    });

    testWidgets('Wash day editor saves the note and products of a wash', (
      tester,
    ) async {
      final day = DateTime(2026, 7, 2);
      home.toggleWashDay(day);
      await tester.pumpWidget(
        createTestApp(
          home: home,
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => WashDayEditorSheet.show(context, day),
                  child: const Text('Open editor'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();
      expect(find.byType(WashDayEditorSheet), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Felt light');
      // The duplicate product must collapse on save, keeping first order.
      await tester.enterText(
        find.byType(TextField).last,
        'Shampoo, Hair mask, Shampoo',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.byType(WashDayEditorSheet), findsNothing);
      final event = home.history.getEventsForDay(day).single;
      expect(event.note, 'Felt light');
      expect(event.products, ['Shampoo', 'Hair mask']);
      expect(repository.events.single.products, ['Shampoo', 'Hair mask']);
    });

    testWidgets('Wash day editor saves the kind chosen in the selector', (
      tester,
    ) async {
      final day = DateTime(2026, 7, 2);
      home.toggleWashDay(day);
      // A stored treatment wash opens with its segment selected.
      home.setWashDetails(day, kind: WashKind.treatment);
      await tester.pumpWidget(
        createTestApp(
          home: home,
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => WashDayEditorSheet.show(context, day),
                  child: const Text('Open editor'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();

      final selector = tester.widget<SegmentedButton<WashKind>>(
        find.byType(SegmentedButton<WashKind>),
      );
      expect(selector.selected, {WashKind.treatment});

      await tester.tap(find.text('Hair mask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.byType(WashDayEditorSheet), findsNothing);
      expect(home.history.getEventsForDay(day).single.kind, WashKind.mask);
      expect(repository.events.single.kind, WashKind.mask);
      expect(home.history.isTreatedWashDay(day), isTrue);
    });

    testWidgets('Wash day editor marks a plain day as wash before editing', (
      tester,
    ) async {
      final day = DateTime(2026, 7, 2);
      await tester.pumpWidget(
        createTestApp(
          home: home,
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => WashDayEditorSheet.show(context, day),
                  child: const Text('Open editor'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();

      // No fields until the day is a wash; the only action marks it.
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('Mark as wash'));
      await tester.pumpAndSettle();

      expect(home.history.isWashDay(day), isTrue);
      expect(find.byType(TextField), findsNWidgets(2));
    });

    testWidgets(
      'Clearing data from the sheet shows the confirmation snackbar',
      (tester) async {
        home.toggleWashDay(DateTime(2026, 7, 2));

        await tester.pumpWidget(
          createTestApp(home: home, settingsViewModel: settingsViewModel),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.folder_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Clear all data'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Clear data'));
        await tester.pumpAndSettle();

        expect(find.text('All data has been cleared'), findsOneWidget);
        expect(home.history.events, isEmpty);
        // The shared helper leaves the surface to the theme instead of
        // repainting it per call site.
        final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
        expect(snackBar.backgroundColor, isNull);
        expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      },
    );

    testWidgets('Cancelled import shows no success message', (tester) async {
      final cancelled = HomeViewModel(repository: repository);
      final cancelledSettings = SettingsViewModel(
        repository: repository,
        fileOperations: fileOps,
        appViewModel: cancelled.appViewModel,
        pickFile: () async => null,
        onHistoryChanged: cancelled.refreshEventsFromStorage,
        onReminderSettingsChanged: cancelled.resyncReminder,
      );

      await tester.pumpWidget(
        createTestApp(home: cancelled, settingsViewModel: cancelledSettings),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.folder_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Import backup (JSON or CSV)'));
      await tester.pumpAndSettle();

      expect(find.text('Data imported successfully'), findsNothing);
    });

    testWidgets(
      'StatsPage displays Hero card and routine metrics when washes exist',
      (tester) async {
        // Add wash events
        home.toggleWashDay(DateTime(2026, 7, 2));
        home.toggleWashDay(DateTime(2026, 7, 5));

        await tester.pumpWidget(
          createTestApp(home: home, child: const StatsPage()),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Next Recommended Wash'), findsOneWidget);
        expect(find.text('Routine cadence'), findsOneWidget);
        // The relative due label under the next-wash date made the hero card
        // taller, and the streak tiles pushed the volume section further
        // down, so it now starts below the test viewport and the lazy
        // ListView only builds it once scrolled into view.
        await tester.scrollUntilVisible(find.text('All time'), 50.0);
        await tester.pumpAndSettle();
        expect(find.text('Volume overview'), findsOneWidget);
        expect(find.text('All time'), findsOneWidget);
        expect(find.text('This week'), findsOneWidget);
        expect(find.text('This month'), findsOneWidget);
        // Average and median are part of the documented statistics contract.
        expect(find.text('Average'), findsOneWidget);
        expect(find.text('Median'), findsOneWidget);
        expect(find.text('3.0 d'), findsWidgets);
      },
    );

    testWidgets('StatsPage shows the treated-wash card figures', (
      tester,
    ) async {
      // Two treated washes 14 days apart and one plain wash between
      // them: the card counts the family, averages its own gaps and
      // dates the last one relative to today (2026-07-06 in test time
      // is not pinned, so only the stable figures are asserted).
      repository.events = [
        WashEvent.create(date: DateTime(2026, 6, 8), kind: WashKind.mask),
        WashEvent(date: DateTime(2026, 6, 15)),
        WashEvent.create(date: DateTime(2026, 6, 22), kind: WashKind.treatment),
      ];
      final seeded = HomeViewModel(repository: repository);

      await tester.pumpWidget(
        createTestApp(home: seeded, child: const StatsPage()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // The interval chart brings its own horizontal Scrollable, so the
      // scroll has to name the page's vertical one explicitly.
      await tester.scrollUntilVisible(
        find.text('Masks & treatments'),
        50.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Masks & treatments'), findsOneWidget);
      expect(find.text('Treated'), findsOneWidget);
      expect(find.text('14.0 d'), findsOneWidget);
      expect(find.text('Average gap'), findsOneWidget);
      expect(find.text('Last one'), findsOneWidget);
      seeded.dispose();
    });

    testWidgets('StatsPage shows streak tiles and the interval chart', (
      tester,
    ) async {
      // Seeded through the repository so the initial load lands on the
      // history directly; toggling first would race that load.
      // A steady 3-day rhythm: four washes, three intervals, streak of 4.
      repository.events = [
        WashEvent(date: DateTime(2026, 6, 1)),
        WashEvent(date: DateTime(2026, 6, 4)),
        WashEvent(date: DateTime(2026, 6, 7)),
        WashEvent(date: DateTime(2026, 6, 10)),
      ];
      final seeded = HomeViewModel(repository: repository);

      await tester.pumpWidget(
        createTestApp(home: seeded, child: const StatsPage()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Once the chart is built the page holds two Scrollables (the list
      // and the chart's horizontal scroller), so name the list's one —
      // the first in tree order — instead of letting the helper guess.
      final pageScrollable = find.byType(Scrollable).first;

      await tester.scrollUntilVisible(
        find.text('Current streak'),
        50.0,
        scrollable: pageScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text('Current streak'), findsOneWidget);
      expect(find.text('Best streak'), findsOneWidget);
      expect(find.text('washes'), findsNWidgets(2));

      await tester.scrollUntilVisible(
        find.text('Interval history'),
        50.0,
        scrollable: pageScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.byType(IntervalChart), findsOneWidget);
      // One bar container per shown interval.
      expect(
        find.descendant(
          of: find.byType(IntervalChart),
          matching: find.byType(Container),
        ),
        findsNWidgets(3),
      );
      // The whole chart reads as one summary to a screen reader.
      expect(
        find.bySemanticsLabel('Intervals between washes in days: 3, 3, 3'),
        findsOneWidget,
      );
    });

    testWidgets('StatsPage hides the interval chart with a single interval', (
      tester,
    ) async {
      repository.events = [
        WashEvent(date: DateTime(2026, 6, 1)),
        WashEvent(date: DateTime(2026, 6, 4)),
      ];
      final seeded = HomeViewModel(repository: repository);

      await tester.pumpWidget(
        createTestApp(home: seeded, child: const StatsPage()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // The streak tiles still render for a two-wash history…
      await tester.scrollUntilVisible(find.text('Current streak'), 50.0);
      await tester.pumpAndSettle();
      expect(find.text('Current streak'), findsOneWidget);

      // …but one interval is not a series, so no chart section appears.
      await tester.scrollUntilVisible(find.text('All time'), 50.0);
      await tester.pumpAndSettle();
      expect(find.text('Interval history'), findsNothing);
      expect(find.byType(IntervalChart), findsNothing);
    });

    testWidgets('Add First Wash in the stats empty state opens the calendar', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp(home: home));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.bar_chart_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Add First Wash'), findsOneWidget);

      await tester.tap(find.text('Add First Wash'));
      await tester.pumpAndSettle();

      expect(find.byType(CalendarWidget), findsOneWidget);
      expect(find.text('Washes This Month'), findsOneWidget);
    });

    testWidgets('Calendar swipe advances exactly one month', (tester) async {
      home.history.setFocusedDay(DateTime(2026, 6, 15));
      await tester.pumpWidget(createTestApp(home: home));
      await tester.pumpAndSettle();

      // The calendar owns the horizontal gesture; a wrapper used to swallow it.
      await tester.drag(find.byType(CalendarWidget), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(home.history.focusedDay.month, 7);
      expect(home.history.focusedDay.isUtc, isFalse);
      expect(home.history.focusedDay.hour, 12);
    });

    testWidgets(
      'Calendar fling advances one month and keeps a local focused day',
      (tester) async {
        home.history.setFocusedDay(DateTime(2026, 6, 15));
        await tester.pumpWidget(createTestApp(home: home));
        await tester.pumpAndSettle();

        await tester.fling(
          find.byType(CalendarWidget),
          const Offset(-300, 0),
          900,
        );
        await tester.pumpAndSettle();

        expect(home.history.focusedDay.month, 7);
        expect(home.history.focusedDay.isUtc, isFalse);
      },
    );

    testWidgets(
      'Month labels name the focused month when it is not the current one',
      (tester) async {
        // January of next year is never the current month, so both month
        // labels must name it instead of claiming "this month" (audit A2).
        final now = DateTime.now();
        final expected = 'January ${now.year + 1}';
        home.toggleWashDay(DateTime(now.year, now.month, 1));
        home.history.setFocusedDay(DateTime(now.year + 1, 1, 15));

        await tester.pumpWidget(createTestApp(home: home));
        await tester.pumpAndSettle();
        // Scoped to the card: the calendar header names the month too.
        expect(
          find.descendant(
            of: find.byType(MonthlyWashesWidget),
            matching: find.text(expected),
          ),
          findsOneWidget,
        );
        expect(find.text('Washes This Month'), findsNothing);

        await tester.pumpWidget(
          createTestApp(home: home, child: const StatsPage()),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.scrollUntilVisible(find.text('All time'), 50.0);
        await tester.pumpAndSettle();
        expect(find.text(expected), findsOneWidget);
        expect(find.text('This month'), findsNothing);
      },
    );

    testWidgets('ConfirmationDialog calls onConfirm when confirmed', (
      tester,
    ) async {
      bool confirmed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => ConfirmationDialog(
                      title: 'Delete routine?',
                      content: 'This cannot be undone.',
                      onConfirm: () => confirmed = true,
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Delete routine?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(confirmed, isTrue);
    });
  });
}
