import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:home_widget/home_widget.dart';
import 'package:hair_wash_tracker/app/app_view_model.dart';
import 'package:hair_wash_tracker/features/home/home_view_model.dart';
import 'package:hair_wash_tracker/features/settings/settings_view_model.dart';
import 'package:hair_wash_tracker/features/stats/stats_view_model.dart';
import 'package:hair_wash_tracker/data/wash_history.dart';
import 'package:hair_wash_tracker/data/repositories/preferences_repository.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:hair_wash_tracker/data/services/file_operations_service.dart';
import 'package:hair_wash_tracker/data/services/reminder_service.dart';
import 'package:hair_wash_tracker/data/services/shortcut_service.dart';
import 'package:hair_wash_tracker/data/services/widget_sync_service.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';
import 'package:hair_wash_tracker/l10n/app_localizations_generated.dart';
import 'package:hair_wash_tracker/domain/models/theme_preference.dart';
import 'package:hair_wash_tracker/features/home/home_page.dart';
import 'package:hair_wash_tracker/core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // Answers taps on the widget's wash-today button in a background isolate.
  // In home_widget 0.10 the registration entry point is named
  // registerInteractivityCallback; registerBackgroundCallback is its
  // deprecated alias for the same platform registration.
  HomeWidget.registerInteractivityCallback(widgetBackgroundCallback);
  runApp(const MyApp());
}

ThemeMode _themeModeFor(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => ThemeMode.system,
  AppThemeMode.light => ThemeMode.light,
  AppThemeMode.dark => ThemeMode.dark,
};

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The composition root: shell state first, then the shared history
    // store, then the home feature (which owns the orchestration around
    // the store and listens to the shell), then the settings feature
    // (which writes through the repository and asks the home feature to
    // reload or re-derive the reminder through the two callbacks) and
    // the stats feature (which reads the store and the shell).
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppViewModel>(
          create: (_) =>
              AppViewModel(preferencesRepository: PreferencesRepository()),
        ),
        ChangeNotifierProvider<WashHistory>(create: (_) => WashHistory()),
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) => HomeViewModel(
            repository: WashRepository(),
            preferencesRepository: PreferencesRepository(),
            appViewModel: context.read<AppViewModel>(),
            history: context.read<WashHistory>(),
            reminderService: ReminderService(),
            widgetSyncService: WidgetSyncService(),
            shortcutService: ShortcutService(),
          ),
        ),
        ChangeNotifierProvider<SettingsViewModel>(
          create: (context) {
            final home = context.read<HomeViewModel>();
            return SettingsViewModel(
              repository: WashRepository(),
              fileOperations: FileOperationsService(),
              appViewModel: context.read<AppViewModel>(),
              preferencesRepository: PreferencesRepository(),
              reminderService: ReminderService(),
              onHistoryChanged: home.refreshEventsFromStorage,
              onReminderSettingsChanged: home.resyncReminder,
            );
          },
        ),
        ChangeNotifierProvider<StatsViewModel>(
          create: (context) => StatsViewModel(
            history: context.read<WashHistory>(),
            appViewModel: context.read<AppViewModel>(),
          ),
        ),
      ],
      child: Consumer<AppViewModel>(
        builder: (context, app, _) {
          return DynamicColorBuilder(
            builder: (lightDynamic, darkDynamic) {
              // System dynamic color applies only when the user kept it
              // enabled in Settings; otherwise the seed preset always wins.
              final light = AppTheme.getTheme(
                app.themePreset,
                Brightness.light,
                dynamicScheme: app.useDynamicColor ? lightDynamic : null,
              );
              final dark = AppTheme.getTheme(
                app.themePreset,
                Brightness.dark,
                dynamicScheme: app.useDynamicColor ? darkDynamic : null,
              );
              return MaterialApp(
                title: 'Hair Wash Tracker',
                debugShowCheckedModeBanner: false,
                themeMode: _themeModeFor(app.themeMode),
                theme: light,
                darkTheme: dark,
                locale: app.flutterLocale,
                // Without these delegates Material widgets (AppBar, dialogs,
                // tooltips) throw "No MaterialLocalizations found" for any
                // locale other than English.
                // The generated delegate rides alongside the material ones
                // while the ARB migration (lane L) is in flight: the
                // hand-written catalogue still serves every string until the
                // call sites move to the generated getters in L2.
                localizationsDelegates: [
                  ...GlobalMaterialLocalizations.delegates,
                  AppLocalizationsGenerated.delegate,
                ],
                supportedLocales: AppLanguage.supported
                    .map((l) => l.locale)
                    .toList(),
                home: const HomePage(),
              );
            },
          );
        },
      ),
    );
  }
}
