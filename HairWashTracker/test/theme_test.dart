import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/models/theme_preference.dart';
import 'package:hair_wash_tracker/utils/app_theme.dart';
import 'package:hair_wash_tracker/utils/theme_palettes.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppTheme and M3 Design Tokens Tests', () {
    test('Shape tokens conform to M3 specifications', () {
      expect(AppTheme.radiusCard, 12.0);
      expect(AppTheme.radiusLarge, 16.0);
      expect(AppTheme.radiusButton, 999.0);
      expect(AppTheme.radiusDialog, 28.0);
    });

    test('8dp spacing system conforms to M3 scale', () {
      expect(AppTheme.spacingScreen, 16.0);
      expect(AppTheme.spacingCard, 16.0);
    });

    test('snackbars use the inverse surface and the shared card radius', () {
      final theme = AppTheme.getTheme(
        AppPresetTheme.warmCoral,
        Brightness.light,
      );

      expect(
        theme.snackBarTheme.backgroundColor,
        theme.colorScheme.inverseSurface,
      );
      expect(
        theme.snackBarTheme.shape,
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
      );
    });

    test(
      'getTheme generates useMaterial3 ThemeData with tonal colorScheme',
      () {
        final lightTheme = AppTheme.getTheme(
          AppPresetTheme.warmCoral,
          Brightness.light,
        );
        expect(lightTheme.useMaterial3, isTrue);
        expect(lightTheme.brightness, Brightness.light);
        expect(lightTheme.colorScheme.primary, isNotNull);

        final darkTheme = AppTheme.getTheme(
          AppPresetTheme.warmCoral,
          Brightness.dark,
        );
        expect(darkTheme.useMaterial3, isTrue);
        expect(darkTheme.brightness, Brightness.dark);
      },
    );

    test('All presets return distinct seed colors', () {
      final seeds = <Color>{};
      for (final preset in AppPresetTheme.values) {
        final seed = AppTheme.getSeedColor(preset);
        // Distinct seeds are what make the four presets visually different.
        expect(seeds.add(seed), isTrue, reason: preset.name);
      }
    });

    test('DynamicScheme override is respected in getTheme', () {
      const customDynamic = ColorScheme.light(primary: Color(0xFF123456));

      final theme = AppTheme.getTheme(
        AppPresetTheme.warmCoral,
        Brightness.light,
        dynamicScheme: customDynamic,
      );

      expect(theme.colorScheme.primary, const Color(0xFF123456));
    });
  });

  group('Mountain palette system', () {
    test('Verdigris carries the exact Mountain seeds in both brightnesses', () {
      for (final brightness in Brightness.values) {
        final palette = ThemePalettes.of(AppPresetTheme.verdigris, brightness);
        expect(palette.seedColor, const Color(0xFF374151));
        expect(palette.secondarySeedColor, const Color(0xFF0D9488));
        expect(palette.tertiarySeedColor, const Color(0xFF6366F1));
      }
    });

    test('each role of the Verdigris scheme comes from its own seed', () {
      for (final brightness in Brightness.values) {
        final scheme = ThemePalettes.schemeOf(
          AppPresetTheme.verdigris,
          brightness,
        );
        Color roleFrom(Color seed) => ColorScheme.fromSeed(
          seedColor: seed,
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.expressive,
        ).primary;
        expect(scheme.primary, roleFrom(const Color(0xFF374151)));
        expect(scheme.secondary, roleFrom(const Color(0xFF0D9488)));
        expect(scheme.tertiary, roleFrom(const Color(0xFF6366F1)));
      }
    });

    test('every preset builds a theme in both brightnesses', () {
      for (final preset in AppPresetTheme.values) {
        for (final brightness in Brightness.values) {
          final theme = AppTheme.getTheme(preset, brightness);
          expect(theme.brightness, brightness, reason: preset.name);
          expect(theme.colorScheme.primary, isNotNull, reason: preset.name);
        }
      }
    });

    // Regression guard for the 1.3.0 device finding: the expressive
    // variant rotates the teal secondary seed to orange, and stock
    // components paint selected states with secondaryContainer, so the
    // navigation pill and the segmented button's active segment came
    // out brown. Selected states must instead carry the secondary
    // seed's own hue, via its tonal spot container.
    test('selected states take the tonal container of the secondary seed', () {
      for (final brightness in Brightness.values) {
        final theme = AppTheme.getTheme(AppPresetTheme.verdigris, brightness);
        final tonalSecondary = ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D9488),
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
        );
        expect(
          theme.navigationBarTheme.indicatorColor,
          tonalSecondary.primaryContainer,
          reason: brightness.name,
        );
        expect(
          theme.navigationBarTheme.indicatorColor,
          isNot(theme.colorScheme.secondaryContainer),
          reason: brightness.name,
        );
        final segmented = theme.segmentedButtonTheme.style!;
        expect(
          segmented.backgroundColor!.resolve({WidgetState.selected}),
          tonalSecondary.primaryContainer,
          reason: brightness.name,
        );
        expect(
          segmented.backgroundColor!.resolve(<WidgetState>{}),
          isNull,
          reason: brightness.name,
        );
        expect(
          segmented.foregroundColor!.resolve({WidgetState.selected}),
          tonalSecondary.onPrimaryContainer,
          reason: brightness.name,
        );
      }
    });

    test('a dynamic scheme keeps its own secondaryContainer for selection', () {
      const dynamic = ColorScheme.dark(
        secondaryContainer: Color(0xFF224466),
        onSecondaryContainer: Color(0xFFDDEEFF),
      );
      final theme = AppTheme.getTheme(
        AppPresetTheme.verdigris,
        Brightness.dark,
        dynamicScheme: dynamic,
      );
      expect(theme.navigationBarTheme.indicatorColor, const Color(0xFF224466));
      final segmented = theme.segmentedButtonTheme.style!;
      expect(
        segmented.backgroundColor!.resolve({WidgetState.selected}),
        const Color(0xFF224466),
      );
    });
  });

  group('ThemePreference Persistence Tests', () {
    test('getThemeMode defaults to system and persists updates', () async {
      final defaultMode = await ThemePreference.getThemeMode();
      expect(defaultMode, AppThemeMode.system);

      await ThemePreference.setThemeMode(AppThemeMode.dark);
      final updatedMode = await ThemePreference.getThemeMode();
      expect(updatedMode, AppThemeMode.dark);
    });

    test('getThemePreset defaults to verdigris and persists updates', () async {
      final defaultPreset = await ThemePreference.getThemePreset();
      expect(defaultPreset, AppPresetTheme.verdigris);

      await ThemePreference.setThemePreset(AppPresetTheme.sageMist);
      final updatedPreset = await ThemePreference.getThemePreset();
      expect(updatedPreset, AppPresetTheme.sageMist);
    });

    test('a preset stored before the palette port still resolves', () async {
      // Installs that picked a preset before the Mountain families
      // arrived stored its enum name; the port must keep reading it.
      SharedPreferences.setMockInitialValues({'theme_preset': 'warmCoral'});
      final preset = await ThemePreference.getThemePreset();
      expect(preset, AppPresetTheme.warmCoral);
    });

    test('getUseDynamicColor defaults to false and persists updates', () async {
      final defaultVal = await ThemePreference.getUseDynamicColor();
      expect(defaultVal, isFalse);

      await ThemePreference.setUseDynamicColor(true);
      final updatedVal = await ThemePreference.getUseDynamicColor();
      expect(updatedVal, isTrue);
    });
  });
}
