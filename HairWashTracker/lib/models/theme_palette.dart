import 'package:material_ui/material_ui.dart';

/// A theme family's three seed colors, ported from Project Mountain's
/// theme system: the primary seed drives the surfaces and the primary
/// role, while the secondary and tertiary seeds drive their own roles,
/// so a family keeps its identity instead of collapsing to one hue.
class ThemeColorPalette {
  const ThemeColorPalette({
    required this.seedColor,
    required this.secondarySeedColor,
    required this.tertiarySeedColor,
  });

  final Color seedColor;
  final Color secondarySeedColor;
  final Color tertiarySeedColor;

  /// Builds the full scheme the Mountain way: one expressive
  /// `ColorScheme.fromSeed` per seed, taking each role group from its
  /// own seed's scheme and the surfaces from the primary's.
  ColorScheme toColorScheme(Brightness brightness) {
    final primaryScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.expressive,
    );
    final secondaryScheme = ColorScheme.fromSeed(
      seedColor: secondarySeedColor,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.expressive,
    );
    final tertiaryScheme = ColorScheme.fromSeed(
      seedColor: tertiarySeedColor,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.expressive,
    );
    return ColorScheme(
      brightness: brightness,
      primary: primaryScheme.primary,
      onPrimary: primaryScheme.onPrimary,
      primaryContainer: primaryScheme.primaryContainer,
      onPrimaryContainer: primaryScheme.onPrimaryContainer,
      primaryFixed: primaryScheme.primaryFixed,
      primaryFixedDim: primaryScheme.primaryFixedDim,
      onPrimaryFixed: primaryScheme.onPrimaryFixed,
      onPrimaryFixedVariant: primaryScheme.onPrimaryFixedVariant,
      secondary: secondaryScheme.primary,
      onSecondary: secondaryScheme.onPrimary,
      secondaryContainer: secondaryScheme.primaryContainer,
      onSecondaryContainer: secondaryScheme.onPrimaryContainer,
      secondaryFixed: secondaryScheme.primaryFixed,
      secondaryFixedDim: secondaryScheme.primaryFixedDim,
      onSecondaryFixed: secondaryScheme.onPrimaryFixed,
      onSecondaryFixedVariant: secondaryScheme.onPrimaryFixedVariant,
      tertiary: tertiaryScheme.primary,
      onTertiary: tertiaryScheme.onPrimary,
      tertiaryContainer: tertiaryScheme.primaryContainer,
      onTertiaryContainer: tertiaryScheme.onPrimaryContainer,
      tertiaryFixed: tertiaryScheme.primaryFixed,
      tertiaryFixedDim: tertiaryScheme.primaryFixedDim,
      onTertiaryFixed: tertiaryScheme.onPrimaryFixed,
      onTertiaryFixedVariant: tertiaryScheme.onPrimaryFixedVariant,
      error: primaryScheme.error,
      onError: primaryScheme.onError,
      errorContainer: primaryScheme.errorContainer,
      onErrorContainer: primaryScheme.onErrorContainer,
      surface: primaryScheme.surface,
      onSurface: primaryScheme.onSurface,
      surfaceDim: primaryScheme.surfaceDim,
      surfaceBright: primaryScheme.surfaceBright,
      surfaceContainerLowest: primaryScheme.surfaceContainerLowest,
      surfaceContainerLow: primaryScheme.surfaceContainerLow,
      surfaceContainer: primaryScheme.surfaceContainer,
      surfaceContainerHigh: primaryScheme.surfaceContainerHigh,
      surfaceContainerHighest: primaryScheme.surfaceContainerHighest,
      onSurfaceVariant: primaryScheme.onSurfaceVariant,
      outline: primaryScheme.outline,
      outlineVariant: primaryScheme.outlineVariant,
      shadow: primaryScheme.shadow,
      scrim: primaryScheme.scrim,
      inverseSurface: primaryScheme.inverseSurface,
      onInverseSurface: primaryScheme.onInverseSurface,
      inversePrimary: primaryScheme.inversePrimary,
      surfaceTint: primaryScheme.surfaceTint,
    );
  }
}
