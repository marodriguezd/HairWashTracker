import 'package:material_ui/material_ui.dart';

import '../models/theme_preference.dart';
import 'theme_palettes.dart';

/// Design tokens for Hair Wash Tracker.
///
/// Colors are always resolved through the Material 3 [ColorScheme]; widgets
/// never hardcode a brand color, so dynamic color and contrast modes apply.
/// Preset schemes come from the palette registry in `theme_palettes.dart`
/// (Project Mountain's theme system, the house identity); only the primary
/// seed is read here, because the settings picker needs a stable,
/// theme-independent swatch per preset.
class AppTheme {
  /// MD3 shape tokens (spec): medium 12, large 16, xl 28, full pill
  static const double radiusCard = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusButton = 999.0;
  static const double radiusDialog = 28.0;

  /// MD3 8dp spacing scale
  static const double spacingScreen = 16.0;
  static const double spacingCard = 16.0;

  /// Content width cap on large screens: one column never exceeds this.
  static const double contentMaxWidth = 840.0;

  /// The M3 type scale is brightness-independent: on-surface colors come from
  /// the [ColorScheme], so one definition serves both themes.
  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 57,
      fontWeight: FontWeight.w300,
      letterSpacing: -0.25,
      height: 1.12,
    ),
    displayMedium: TextStyle(
      fontSize: 45,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.16,
    ),
    displaySmall: TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      height: 1.22,
    ),
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.25,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.29,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      height: 1.33,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      height: 1.27,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
      height: 1.5,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
      height: 1.43,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      height: 1.33,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.33,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.45,
    ),
  );

  static Color getSeedColor(AppPresetTheme preset) =>
      ThemePalettes.of(preset, Brightness.light).seedColor;

  static ThemeData getTheme(
    AppPresetTheme preset,
    Brightness brightness, {
    ColorScheme? dynamicScheme,
  }) {
    final ColorScheme scheme =
        dynamicScheme ?? ThemePalettes.schemeOf(preset, brightness);

    // Selected-state surfaces (the navigation bar's indicator pill, the
    // segmented button's active segment) are painted with
    // secondaryContainer by stock Material 3 components. In the ported
    // Mountain scheme that role comes from the secondary seed rendered
    // with the expressive variant, which rotates the seed's hue — teal
    // lands on orange, so selected states read brown. Mountain never
    // shows this because its navigation is custom glass; stock
    // components expose it. The correction stays at the component
    // layer: the scheme itself remains Mountain's, and selected states
    // take their container from the family's own secondary seed
    // rendered with the tonal spot variant — the variant Material You
    // itself uses — so the hue stays the family's. A dynamic
    // (wallpaper) scheme already carries tonal containers and keeps
    // its own secondaryContainer untouched.
    final Color selectionContainer;
    final Color onSelectionContainer;
    if (dynamicScheme != null) {
      selectionContainer = scheme.secondaryContainer;
      onSelectionContainer = scheme.onSecondaryContainer;
    } else {
      final tonalSecondary = ColorScheme.fromSeed(
        seedColor: ThemePalettes.of(preset, brightness).secondarySeedColor,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
      );
      selectionContainer = tonalSecondary.primaryContainer;
      onSelectionContainer = tonalSecondary.onPrimaryContainer;
    }

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      // Material 3 Expressive page transitions, the same choice Project
      // Mountain made: on Android the predictive-back builder ties the
      // transition to the back gesture instead of playing a canned one.
      // Other platforms keep their default builders.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusDialog),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(radiusDialog),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: selectionContainer,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? IconThemeData(color: onSelectionContainer)
              : null,
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: selectionContainer,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? selectionContainer
                : null,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? onSelectionContainer
                : null,
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? onSelectionContainer
                : null,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 2,
        elevation: 0,
        centerTitle: true,
        foregroundColor: scheme.onSurface,
        titleTextStyle: _textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
      ),
      textTheme: _textTheme,
    );
  }
}
