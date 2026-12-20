import 'package:material_ui/material_ui.dart';

import '../../../domain/models/theme_palette.dart';

// Light palettes, ported from Project Mountain's theme system (the
// house identity): the same nine families with the same seeds —
// Mountain defines identical seed triples for light and dark and lets
// the brightness drive the tonal mapping. Mountain's own fallback pair
// is not ported: HairWashTracker's default is the Verdigris family
// itself. The four original HairWashTracker presets close the file as
// single-hue palettes — all three seeds equal — which is the closest
// expression of their old single-seed schemes inside the palette
// system.
//
// Verdigris crosses its secondary and tertiary seeds in both
// brightnesses, matching how Mountain's rendered dark scheme assigns
// the two role groups; see dark_palettes.dart. No light render of
// Mountain's was available to sample, so the light family carries no
// role overrides.

const ThemeColorPalette verdigrisLightPalette = ThemeColorPalette(
  seedColor: Color(0xFF374151),
  secondarySeedColor: Color(0xFF6366F1),
  tertiarySeedColor: Color(0xFF0D9488),
);

const ThemeColorPalette mochaLightPalette = ThemeColorPalette(
  seedColor: Color(0xFF8B6914),
  secondarySeedColor: Color(0xFF6B4423),
  tertiarySeedColor: Color(0xFFA67B5B),
);

const ThemeColorPalette blossomLightPalette = ThemeColorPalette(
  seedColor: Color(0xFFE8B4B8),
  secondarySeedColor: Color(0xFF82B366),
  tertiarySeedColor: Color(0xFFB8A9C9),
);

const ThemeColorPalette midnightLightPalette = ThemeColorPalette(
  seedColor: Color(0xFF1E3A5F),
  secondarySeedColor: Color(0xFF005A45),
  tertiarySeedColor: Color(0xFF3D2B8C),
);

const ThemeColorPalette dawnLightPalette = ThemeColorPalette(
  seedColor: Color(0xFFFF6B6B),
  secondarySeedColor: Color(0xFFFFD93D),
  tertiarySeedColor: Color(0xFF6BCB77),
);

const ThemeColorPalette twilightLightPalette = ThemeColorPalette(
  seedColor: Color(0xFF7B68EE),
  secondarySeedColor: Color(0xFFFF6B9D),
  tertiarySeedColor: Color(0xFFFFA07A),
);

const ThemeColorPalette forestLightPalette = ThemeColorPalette(
  seedColor: Color(0xFF2D5016),
  secondarySeedColor: Color(0xFF87A878),
  tertiarySeedColor: Color(0xFFB87D4B),
);

const ThemeColorPalette sunsetLightPalette = ThemeColorPalette(
  seedColor: Color(0xFFFF6B35),
  secondarySeedColor: Color(0xFFF7931E),
  tertiarySeedColor: Color(0xFFFFD23F),
);

const ThemeColorPalette arcticLightPalette = ThemeColorPalette(
  seedColor: Color(0xFF2C3E50),
  secondarySeedColor: Color(0xFF5D8AA8),
  tertiarySeedColor: Color(0xFF87CEEB),
);

const ThemeColorPalette warmCoralLightPalette = ThemeColorPalette(
  seedColor: Color(0xFFE07A5F),
  secondarySeedColor: Color(0xFFE07A5F),
  tertiarySeedColor: Color(0xFFE07A5F),
);

const ThemeColorPalette lavenderMistLightPalette = ThemeColorPalette(
  seedColor: Color(0xFF9B5DE5),
  secondarySeedColor: Color(0xFF9B5DE5),
  tertiarySeedColor: Color(0xFF9B5DE5),
);

const ThemeColorPalette sageMistLightPalette = ThemeColorPalette(
  seedColor: Color(0xFF588157),
  secondarySeedColor: Color(0xFF588157),
  tertiarySeedColor: Color(0xFF588157),
);

const ThemeColorPalette oceanBlueLightPalette = ThemeColorPalette(
  seedColor: Color(0xFF0077B6),
  secondarySeedColor: Color(0xFF0077B6),
  tertiarySeedColor: Color(0xFF0077B6),
);
