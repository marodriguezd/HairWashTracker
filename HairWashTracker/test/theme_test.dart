import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/data/repositories/preferences_repository.dart';
import 'package:hair_wash_tracker/domain/models/theme_preference.dart';
import 'package:hair_wash_tracker/core/theme/app_theme.dart';
import 'package:hair_wash_tracker/core/theme/theme_palettes.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppTheme and M3 Design Tokens Tests', () {
    test('Shape tokens follow M3, except the card radius', () {
      // The card radius deliberately departs from the M3 spec's 12dp:
      // the house line takes Project Mountain's measured container
      // radius (about 24dp on its rendered cards) instead.
      expect(AppTheme.radiusCard, 24.0);
      expect(AppTheme.radiusLarge, 16.0);
      expect(AppTheme.radiusFull, 999.0);
      expect(AppTheme.radiusDialog, 28.0);
      expect(AppTheme.radiusButtonExpressive, 16.0);
      expect(AppTheme.radiusButtonExpressivePressed, 8.0);
    });

    test('buttons run the expressive variant with the house squircle', () {
      final theme = AppTheme.getTheme(
        AppPresetTheme.warmCoral,
        Brightness.light,
      );

      // The variant supplies the expressive size scale and press
      // machinery; TextButton's theme has no variant field in this
      // fork version, so it is covered by the pinned shape alone.
      expect(theme.filledButtonTheme.variant, StyleVariant.material3Expressive);
      expect(
        theme.outlinedButtonTheme.variant,
        StyleVariant.material3Expressive,
      );
      expect(theme.iconButtonTheme.variant, StyleVariant.material3Expressive);

      // The pinned shape is a squircle at rest and the tighter
      // expressive squircle while pressed — never a stadium.
      final filledShape = theme.filledButtonTheme.style!.shape!;
      final atRest = filledShape.resolve({}) as RoundedSuperellipseBorder;
      expect(
        atRest.borderRadius,
        BorderRadius.circular(AppTheme.radiusButtonExpressive),
      );
      final pressed = filledShape.resolve({
        WidgetState.pressed,
      }) as RoundedSuperellipseBorder;
      expect(
        pressed.borderRadius,
        BorderRadius.circular(AppTheme.radiusButtonExpressivePressed),
      );
      final textShape = theme.textButtonTheme.style!.shape!;
      expect(textShape.resolve({}), isA<RoundedSuperellipseBorder>());
    });

    test('the segmented control takes the house squircle from its theme', () {
      final theme = AppTheme.getTheme(
        AppPresetTheme.warmCoral,
        Brightness.light,
      );

      final shape = theme.segmentedButtonTheme.style!.shape!.resolve({});
      expect(shape, isA<RoundedSuperellipseBorder>());
      expect(
        (shape as RoundedSuperellipseBorder).borderRadius,
        BorderRadius.circular(12),
      );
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
    // Verdigris does not carry Mountain's palette-file seeds literally:
    // Mountain's shipped app renders a scheme its file does not
    // produce, so the family follows the rendered scheme, sampled from
    // the real interface on 17 Dec 2026. In the render the secondary
    // group is the mint the indigo seed generates and the tertiary
    // group is the warm orange the teal seed generates — the two seeds
    // are crossed against the file.
    test('Verdigris carries the crossed seeds in both brightnesses', () {
      for (final brightness in Brightness.values) {
        final palette = ThemePalettes.of(AppPresetTheme.verdigris, brightness);
        expect(palette.seedColor, const Color(0xFF374151));
        expect(palette.secondarySeedColor, const Color(0xFF6366F1));
        expect(palette.tertiarySeedColor, const Color(0xFF0D9488));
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
        expect(scheme.secondary, roleFrom(const Color(0xFF6366F1)));
        expect(scheme.tertiary, roleFrom(const Color(0xFF0D9488)));
      }
    });

    // The dark Verdigris scheme must land on the values sampled from
    // Project Mountain's real interface (histogram sampling, 17 Dec
    // 2026): generation reaches most of them once the seeds are
    // crossed, and the palette's role overrides pin the rest.
    test('dark Verdigris matches the sampled Mountain render', () {
      final scheme = ThemePalettes.schemeOf(
        AppPresetTheme.verdigris,
        Brightness.dark,
      );
      expect(scheme.surface, const Color(0xFF11131A));
      expect(scheme.onSurface, const Color(0xFFFFFFFF));
      expect(scheme.onSurfaceVariant, const Color(0xFFC4C5D6));
      expect(scheme.surfaceContainerLow, const Color(0xFF1A1B23));
      expect(scheme.surfaceContainerHigh, const Color(0xFF24282B));
      expect(scheme.surfaceContainerHighest, const Color(0xFF33343C));
      expect(scheme.primary, const Color(0xFFA5D48B));
      expect(scheme.onPrimary, const Color(0xFF123802));
      expect(scheme.primaryContainer, const Color(0xFF295017));
      expect(scheme.onPrimaryContainer, const Color(0xFFC0F0A5));
      expect(scheme.secondary, const Color(0xFF85D7AE));
      expect(scheme.secondaryContainer, const Color(0xFF404E40));
      expect(scheme.tertiary, const Color(0xFFFFB86A));
      expect(scheme.tertiaryContainer, const Color(0xFF503227));
      expect(scheme.onTertiaryContainer, const Color(0xFFFFB86A));
      expect(scheme.outline, const Color(0xFF545560));
      expect(scheme.error, const Color(0xFFFFB4AB));
      expect(scheme.errorContainer, const Color(0xFF560D16));
      expect(scheme.onErrorContainer, const Color(0xFFFFDAD6));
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

    // Regression guard for the 1.3.0 device finding: stock components
    // paint selected states with secondaryContainer, which the
    // expressive variant rotates to brown on Verdigris, so the rail's
    // indicator and the segmented button's active segment came out
    // brown. Selected states take the scheme's primaryContainer pair
    // instead — the roles Mountain's own selected pill and chip render
    // with (#295017 / #C0F0A5 on Verdigris dark, sampled 17 Dec 2026).
    // The assertions sit on the rail theme because the compact
    // island reads the scheme directly; there is no NavigationBar
    // theme left to assert on.
    test('selected states take the scheme primaryContainer pair', () {
      for (final brightness in Brightness.values) {
        final theme = AppTheme.getTheme(AppPresetTheme.verdigris, brightness);
        final scheme = theme.colorScheme;
        expect(
          theme.navigationRailTheme.indicatorColor,
          scheme.primaryContainer,
          reason: brightness.name,
        );
        expect(
          theme.navigationRailTheme.indicatorColor,
          isNot(scheme.secondaryContainer),
          reason: brightness.name,
        );
        final segmented = theme.segmentedButtonTheme.style!;
        expect(
          segmented.backgroundColor!.resolve({WidgetState.selected}),
          scheme.primaryContainer,
          reason: brightness.name,
        );
        expect(
          segmented.backgroundColor!.resolve(<WidgetState>{}),
          isNull,
          reason: brightness.name,
        );
        expect(
          segmented.foregroundColor!.resolve({WidgetState.selected}),
          scheme.onPrimaryContainer,
          reason: brightness.name,
        );
      }
    });

    test('a dynamic scheme keeps its own primaryContainer for selection', () {
      const dynamic = ColorScheme.dark(
        primaryContainer: Color(0xFF224466),
        onPrimaryContainer: Color(0xFFDDEEFF),
      );
      final theme = AppTheme.getTheme(
        AppPresetTheme.verdigris,
        Brightness.dark,
        dynamicScheme: dynamic,
      );
      expect(theme.navigationRailTheme.indicatorColor, const Color(0xFF224466));
      final segmented = theme.segmentedButtonTheme.style!;
      expect(
        segmented.backgroundColor!.resolve({WidgetState.selected}),
        const Color(0xFF224466),
      );
    });
  });

  group('PreferencesRepository Theme Persistence Tests', () {
    final preferences = PreferencesRepository();

    test('getThemeMode defaults to system and persists updates', () async {
      final defaultMode = await preferences.getThemeMode();
      expect(defaultMode, AppThemeMode.system);

      await preferences.setThemeMode(AppThemeMode.dark);
      final updatedMode = await preferences.getThemeMode();
      expect(updatedMode, AppThemeMode.dark);
    });

    test('getThemePreset defaults to verdigris and persists updates', () async {
      final defaultPreset = await preferences.getThemePreset();
      expect(defaultPreset, AppPresetTheme.verdigris);

      await preferences.setThemePreset(AppPresetTheme.sageMist);
      final updatedPreset = await preferences.getThemePreset();
      expect(updatedPreset, AppPresetTheme.sageMist);
    });

    test('a preset stored before the palette port still resolves', () async {
      // Installs that picked a preset before the Mountain families
      // arrived stored its enum name; the port must keep reading it.
      SharedPreferences.setMockInitialValues({'theme_preset': 'warmCoral'});
      final preset = await preferences.getThemePreset();
      expect(preset, AppPresetTheme.warmCoral);
    });

    test('getUseDynamicColor defaults to false and persists updates', () async {
      final defaultVal = await preferences.getUseDynamicColor();
      expect(defaultVal, isFalse);

      await preferences.setUseDynamicColor(true);
      final updatedVal = await preferences.getUseDynamicColor();
      expect(updatedVal, isTrue);
    });

    test(
      'getUseDynamicColor falls back to false when the read fails',
      () async {
        // A non-bool stored under the key makes the typed read throw
        // inside the repository; the fallback must be the documented
        // default (dynamic color is opt-in), never true.
        SharedPreferences.setMockInitialValues({
          'use_dynamic_color': 'not-a-bool',
        });
        final value = await preferences.getUseDynamicColor();
        expect(value, isFalse);
      },
    );
  });
}
