import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:home_widget/home_widget.dart';
import 'package:hair_wash_tracker/providers/app_controller.dart';
import 'package:hair_wash_tracker/data/repositories/preferences_repository.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:hair_wash_tracker/data/services/file_operations_service.dart';
import 'package:hair_wash_tracker/data/services/reminder_service.dart';
import 'package:hair_wash_tracker/data/services/shortcut_service.dart';
import 'package:hair_wash_tracker/data/services/widget_sync_service.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';
import 'package:hair_wash_tracker/l10n/app_localizations_generated.dart';
import 'package:hair_wash_tracker/models/theme_preference.dart';
import 'package:hair_wash_tracker/ui/pages/home_page.dart';
import 'package:hair_wash_tracker/utils/app_theme.dart';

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
    return ChangeNotifierProvider(
      create: (context) => AppController(
        repository: WashRepository(),
        preferencesRepository: PreferencesRepository(),
        fileOperations: FileOperationsService(),
        reminderService: ReminderService(),
        widgetSyncService: WidgetSyncService(),
        shortcutService: ShortcutService(),
      ),
      child: Consumer<AppController>(
        builder: (context, controller, _) {
          return DynamicColorBuilder(
            builder: (lightDynamic, darkDynamic) {
              // System dynamic color applies only when the user kept it
              // enabled in Settings; otherwise the seed preset always wins.
              final light = AppTheme.getTheme(
                controller.themePreset,
                Brightness.light,
                dynamicScheme: controller.useDynamicColor ? lightDynamic : null,
              );
              final dark = AppTheme.getTheme(
                controller.themePreset,
                Brightness.dark,
                dynamicScheme: controller.useDynamicColor ? darkDynamic : null,
              );
              return MaterialApp(
                title: 'Hair Wash Tracker',
                debugShowCheckedModeBanner: false,
                themeMode: _themeModeFor(controller.themeMode),
                theme: light,
                darkTheme: dark,
                locale: controller.flutterLocale,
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
