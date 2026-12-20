import 'package:material_ui/material_ui.dart';

import '../../../domain/models/theme_palette.dart';

// Dark palettes, ported from Project Mountain's theme system (the
// house identity): the same nine families with the same seeds.
// Mountain's own fallback pair is not ported: HairWashTracker's default
// is the Verdigris family itself. The four original HairWashTracker
// presets close the file as single-hue palettes — all three seeds equal
// — which is the closest expression of their old single-seed schemes
// inside the palette system.
//
// Verdigris is the one exception to a literal seed port: Mountain's
// shipped app renders a scheme its palette file does not produce, so
// this family follows the rendered scheme instead, sampled role by
// role from Mountain's real interface on 17 Dec 2026. In the render,
// the secondary role group is the mint the indigo seed generates and
// the tertiary group is the warm orange the teal seed generates, so
// the two seeds are crossed here; the roles no seed reaches are pinned
// in roleOverrides with the sampled values.

const ThemeColorPalette verdigrisDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFF374151),
  secondarySeedColor: Color(0xFF6366F1),
  tertiarySeedColor: Color(0xFF0D9488),
  roleOverrides: PaletteRoleOverrides(
    onSurface: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFF24282B),
    secondaryContainer: Color(0xFF404E40),
    tertiaryContainer: Color(0xFF503227),
    onTertiaryContainer: Color(0xFFFFB86A),
    outline: Color(0xFF545560),
    errorContainer: Color(0xFF560D16),
  ),
);

const ThemeColorPalette mochaDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFF8B6914),
  secondarySeedColor: Color(0xFF6B4423),
  tertiarySeedColor: Color(0xFFA67B5B),
);

const ThemeColorPalette blossomDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFFE8B4B8),
  secondarySeedColor: Color(0xFF82B366),
  tertiarySeedColor: Color(0xFFB8A9C9),
);

const ThemeColorPalette midnightDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFF1E3A5F),
  secondarySeedColor: Color(0xFF005A45),
  tertiarySeedColor: Color(0xFF3D2B8C),
);

const ThemeColorPalette dawnDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFFFF6B6B),
  secondarySeedColor: Color(0xFFFFD93D),
  tertiarySeedColor: Color(0xFF6BCB77),
);

const ThemeColorPalette twilightDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFF7B68EE),
  secondarySeedColor: Color(0xFFFF6B9D),
  tertiarySeedColor: Color(0xFFFFA07A),
);

const ThemeColorPalette forestDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFF2D5016),
  secondarySeedColor: Color(0xFF87A878),
  tertiarySeedColor: Color(0xFFB87D4B),
);

const ThemeColorPalette sunsetDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFFFF6B35),
  secondarySeedColor: Color(0xFFF7931E),
  tertiarySeedColor: Color(0xFFFFD23F),
);

const ThemeColorPalette arcticDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFF2C3E50),
  secondarySeedColor: Color(0xFF5D8AA8),
  tertiarySeedColor: Color(0xFF87CEEB),
);

const ThemeColorPalette warmCoralDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFFE07A5F),
  secondarySeedColor: Color(0xFFE07A5F),
  tertiarySeedColor: Color(0xFFE07A5F),
);

const ThemeColorPalette lavenderMistDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFF9B5DE5),
  secondarySeedColor: Color(0xFF9B5DE5),
  tertiarySeedColor: Color(0xFF9B5DE5),
);

const ThemeColorPalette sageMistDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFF588157),
  secondarySeedColor: Color(0xFF588157),
  tertiarySeedColor: Color(0xFF588157),
);

const ThemeColorPalette oceanBlueDarkPalette = ThemeColorPalette(
  seedColor: Color(0xFF0077B6),
  secondarySeedColor: Color(0xFF0077B6),
  tertiarySeedColor: Color(0xFF0077B6),
);
