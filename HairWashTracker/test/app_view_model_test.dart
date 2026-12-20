import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/app/app_view_model.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';
import 'package:hair_wash_tracker/domain/models/theme_preference.dart';
import 'package:hair_wash_tracker/domain/models/wash_event.dart';
import 'package:hair_wash_tracker/features/home/home_view_model.dart';
import 'package:hair_wash_tracker/data/repositories/preferences_repository.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:hair_wash_tracker/data/services/reminder_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockDataRepository implements WashRepository {
  List<WashEvent> events = [];

  @override
  Future<List<WashEvent>> loadWashEvents() async => events;

  @override
  Future<void> saveWashEvents(List<WashEvent> events) async {
    this.events = List.from(events);
  }

  @override
  Future<void> clearWashEvents() async {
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
  Future<void> cancelAll() async {}

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }
}

void main() {
  // Ensure SharedPreferences is mocked since the preferences repository
  // reads through SharedPreferences.getInstance().
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppViewModel Tests', () {
    late AppViewModel appViewModel;

    setUp(() {
      appViewModel = AppViewModel();
    });

    test('Initial state loads the documented defaults', () async {
      // Allow the async initial load to finish.
      await Future<void>.delayed(Duration.zero);
      expect(appViewModel.themeMode, AppThemeMode.system);
      expect(appViewModel.themePreset, AppPresetTheme.verdigris);
      expect(appViewModel.useDynamicColor, isFalse);
      expect(appViewModel.languageCode, 'auto');
    });

    test('Theme setting updates state', () {
      appViewModel.setThemeMode(AppThemeMode.dark);
      expect(appViewModel.themeMode, AppThemeMode.dark);
    });

    test('themePreset loading and updating works', () async {
      await Future<void>.delayed(Duration.zero);
      expect(appViewModel.themePreset, AppPresetTheme.verdigris);

      appViewModel.setThemePreset(AppPresetTheme.lavenderMist);
      expect(appViewModel.themePreset, AppPresetTheme.lavenderMist);
    });

    test('dynamic color defaults to off and preset opts out', () async {
      await Future<void>.delayed(Duration.zero);
      expect(appViewModel.useDynamicColor, isFalse);

      appViewModel.setThemePreset(AppPresetTheme.oceanBlue);
      expect(appViewModel.useDynamicColor, isFalse);
      expect(appViewModel.themePreset, AppPresetTheme.oceanBlue);

      appViewModel.setUseDynamicColor(true);
      expect(appViewModel.useDynamicColor, isTrue);
    });

    test(
      'changing the language republishes the reminder in the new language',
      () async {
        final reminders = FakeReminderService();
        final localized = HomeViewModel(
          repository: MockDataRepository(),
          appViewModel: appViewModel,
          reminderService: reminders,
        );
        await Future<void>.delayed(Duration.zero);
        // Reminders are enabled through the persisted preference (the
        // settings feature owns the switch) and synced once in the
        // current language, mirroring the startup state.
        await PreferencesRepository().setReminderEnabled(true);
        await localized.resyncReminder();
        reminders.syncCalls = 0;
        final bodyBefore = reminders.lastBody;

        await appViewModel.setLanguageCode('de');
        // The republish rides the shell's change notification into the home
        // ViewModel; let the unawaited sync land.
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        // The scheduled notification is composed at programming time, so
        // the language change must re-program it (audit finding A5). The
        // title is the app's name in every language, so the body is the
        // discriminating string.
        expect(reminders.syncCalls, greaterThanOrEqualTo(1));
        expect(
          reminders.lastTitle,
          lookupAppLocalizations(const Locale('de')).appTitle,
        );
        expect(
          reminders.lastBody,
          lookupAppLocalizations(const Locale('de')).notifWashDayBody,
        );
        expect(reminders.lastBody, isNot(bodyBefore));
      },
    );
  });
}
