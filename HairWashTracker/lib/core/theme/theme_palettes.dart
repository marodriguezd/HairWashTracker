import 'package:material_ui/material_ui.dart';

import '../../domain/models/theme_palette.dart';
import '../../domain/models/theme_preference.dart';
import 'palettes/dark_palettes.dart';
import 'palettes/light_palettes.dart';

/// Registry of every preset's light/dark palette pair, ported from
/// Project Mountain's `ThemePalettes`: [AppTheme] builds each preset's
/// scheme from here, so the picker, the themes and the tests all read
/// the same source of truth.
abstract final class ThemePalettes {
  static const Map<
    AppPresetTheme,
    ({ThemeColorPalette light, ThemeColorPalette dark})
  >
  _byPreset = {
    AppPresetTheme.verdigris: (
      light: verdigrisLightPalette,
      dark: verdigrisDarkPalette,
    ),
    AppPresetTheme.mocha: (light: mochaLightPalette, dark: mochaDarkPalette),
    AppPresetTheme.blossom: (
      light: blossomLightPalette,
      dark: blossomDarkPalette,
    ),
    AppPresetTheme.midnight: (
      light: midnightLightPalette,
      dark: midnightDarkPalette,
    ),
    AppPresetTheme.dawn: (light: dawnLightPalette, dark: dawnDarkPalette),
    AppPresetTheme.twilight: (
      light: twilightLightPalette,
      dark: twilightDarkPalette,
    ),
    AppPresetTheme.forest: (light: forestLightPalette, dark: forestDarkPalette),
    AppPresetTheme.sunset: (light: sunsetLightPalette, dark: sunsetDarkPalette),
    AppPresetTheme.arctic: (light: arcticLightPalette, dark: arcticDarkPalette),
    AppPresetTheme.warmCoral: (
      light: warmCoralLightPalette,
      dark: warmCoralDarkPalette,
    ),
    AppPresetTheme.lavenderMist: (
      light: lavenderMistLightPalette,
      dark: lavenderMistDarkPalette,
    ),
    AppPresetTheme.sageMist: (
      light: sageMistLightPalette,
      dark: sageMistDarkPalette,
    ),
    AppPresetTheme.oceanBlue: (
      light: oceanBlueLightPalette,
      dark: oceanBlueDarkPalette,
    ),
  };

  static ThemeColorPalette of(AppPresetTheme preset, Brightness brightness) {
    final pair = _byPreset[preset]!;
    return brightness == Brightness.light ? pair.light : pair.dark;
  }

  /// The exact scheme the app applies for [preset] at [brightness]
  /// (the same value `AppTheme` builds from [of]).
  static ColorScheme schemeOf(AppPresetTheme preset, Brightness brightness) =>
      of(preset, brightness).toColorScheme(brightness);
}
