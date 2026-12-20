import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/app_view_model.dart';
import '../../models/theme_preference.dart';
import '../../utils/haptics.dart';

class ThemeSwitch extends StatelessWidget {
  const ThemeSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppViewModel>();
    final themeMode = app.themeMode;
    return SegmentedButton<AppThemeMode>(
      segments: [
        ButtonSegment(
          value: AppThemeMode.light,
          label: Text(app.tr('themeLight')),
          icon: const Icon(Icons.light_mode_outlined, size: 18),
        ),
        ButtonSegment(
          value: AppThemeMode.dark,
          label: Text(app.tr('themeDark')),
          icon: const Icon(Icons.dark_mode_outlined, size: 18),
        ),
        ButtonSegment(
          value: AppThemeMode.system,
          label: Text(app.tr('themeAuto')),
          icon: const Icon(Icons.settings_suggest_outlined, size: 18),
        ),
      ],
      selected: {themeMode},
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(visualDensity: VisualDensity.compact),
      onSelectionChanged: (selection) {
        Haptics.selectionHaptic();
        context.read<AppViewModel>().setThemeMode(selection.first);
      },
    );
  }
}
