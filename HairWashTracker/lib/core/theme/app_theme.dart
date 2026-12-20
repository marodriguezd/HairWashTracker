import 'package:material_ui/material_ui.dart';

import '../../domain/models/theme_preference.dart';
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
  /// Shape tokens. The card radius follows Project Mountain's containers
  /// as measured on its real interface (about 24dp on its task cards),
  /// not the MD3 spec's medium 12; large 16, xl 28, full pill.
  static const double radiusCard = 24.0;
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
  ///
  /// The display face is Syne, Project Mountain's typographic line adapted
  /// to this scale: display, headline and titleLarge styles render in Syne
  /// with Mountain's weights and tight tracking, the remaining titles firm
  /// up to w600 in the platform sans, and body and label tracking follows
  /// Mountain's tighter values instead of the stock M3 ones.
  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'Syne',
      fontSize: 57,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.0,
      height: 1.12,
    ),
    displayMedium: TextStyle(
      fontFamily: 'Syne',
      fontSize: 45,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.16,
    ),
    displaySmall: TextStyle(
      fontFamily: 'Syne',
      fontSize: 36,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.22,
    ),
    headlineLarge: TextStyle(
      fontFamily: 'Syne',
      fontSize: 32,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.25,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Syne',
      fontSize: 28,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.29,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'Syne',
      fontSize: 24,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.33,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Syne',
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      height: 1.27,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.5,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.15,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.2,
      height: 1.33,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
      height: 1.43,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
      height: 1.33,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.8,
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
    // segmented button's active segment) default to secondaryContainer
    // in stock Material 3 components. Project Mountain's own interface
    // paints its selected pill and selected chip with primaryContainer
    // instead — sampled from the real app on 17 Dec 2026 (#295017 with
    // #C0F0A5 text on Verdigris dark) — so selected states here take
    // the scheme's primaryContainer pair for every scheme, dynamic
    // included. That also keeps the rotated expressive
    // secondaryContainer (brown on Verdigris, the 1.3.0 device
    // finding) out of selection entirely.
    final Color selectionContainer = scheme.primaryContainer;
    final Color onSelectionContainer = scheme.onPrimaryContainer;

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
        // Cards sit on the low container step, the step Mountain's own
        // cards render on (#1A1B23 on Verdigris dark); the high step is
        // reserved for elevated pieces such as dialogs.
        color: scheme.surfaceContainerLow,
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
          color: scheme.onSurface,
        ),
      ),
      textTheme: _textTheme,
    );
  }
}
