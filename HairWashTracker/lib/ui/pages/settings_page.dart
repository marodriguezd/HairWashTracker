import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/language_preference.dart';
import '../../models/theme_preference.dart';
import '../../providers/app_controller.dart';
import '../../utils/app_theme.dart';
import '../../utils/haptics.dart';
import '../widgets/frosted_navigation_bar.dart';
import '../widgets/theme_switch.dart';

/// Settings page: language, appearance (theme mode + accent color) and
/// wash-day reminders.
///
/// Accent defaults to the Verdigris house palette. Picking a preset
/// seed opts out of dynamic color; selecting "System" opts back into
/// the wallpaper color on Android 12+.
class SettingsPage extends StatelessWidget {
  final bool embed;
  const SettingsPage({super.key, this.embed = false});

  // A pure value mapping, so it is a switch expression: exhaustiveness
  // comes from the enum itself, and adding a preset without a label
  // becomes a compile error here instead of a silent fall-through.
  static String presetLabel(AppPresetTheme preset, AppController controller) =>
      switch (preset) {
        AppPresetTheme.verdigris => controller.tr('presetVerdigris'),
        AppPresetTheme.mocha => controller.tr('presetMocha'),
        AppPresetTheme.blossom => controller.tr('presetBlossom'),
        AppPresetTheme.midnight => controller.tr('presetMidnight'),
        AppPresetTheme.dawn => controller.tr('presetDawn'),
        AppPresetTheme.twilight => controller.tr('presetTwilight'),
        AppPresetTheme.forest => controller.tr('presetForest'),
        AppPresetTheme.sunset => controller.tr('presetSunset'),
        AppPresetTheme.arctic => controller.tr('presetArctic'),
        AppPresetTheme.warmCoral => controller.tr('presetWarmCoral'),
        AppPresetTheme.lavenderMist => controller.tr('presetLavender'),
        AppPresetTheme.sageMist => controller.tr('presetSage'),
        AppPresetTheme.oceanBlue => controller.tr('presetOcean'),
      };

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final Widget list = ListView(
      // Embedded, this list scrolls under the shell's floating
      // navigation island, so it needs extra room at the end for the
      // last row to clear the bar; the standalone route keeps the
      // plain screen padding on every side.
      padding: EdgeInsets.fromLTRB(
        AppTheme.spacingScreen,
        AppTheme.spacingScreen,
        AppTheme.spacingScreen,
        AppTheme.spacingScreen + (embed ? frostedNavigationBarClearance : 0),
      ),
      children: [
        Text(
          controller.tr('setLanguage'),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.75,
          ),
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.tr('setLanguageDesc'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: controller.languageCode,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                DropdownMenuItem(
                  value: LanguagePreference.auto,
                  child: Text(controller.tr('setLangAuto')),
                ),
                ...AppLanguage.supported.map(
                  (lang) => DropdownMenuItem(
                    value: lang.code,
                    child: Text(lang.nativeName),
                  ),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;
                Haptics.selectionHaptic();
                controller.setLanguageCode(value);
              },
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(
          controller.tr('setAppearance'),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.75,
          ),
        ),
        const SizedBox(height: 12),
        const ThemeSwitch(),
        const SizedBox(height: 32),
        Text(
          controller.tr('setAccent'),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.75,
          ),
        ),
        const SizedBox(height: 12),
        Consumer<AppController>(
          builder: (context, controller, _) {
            final scheme = Theme.of(context).colorScheme;
            return Column(
              children: [
                _AccentTile(
                  title: controller.tr('setAccentSystem'),
                  subtitle: controller.tr('setAccentSystemDesc'),
                  selected: controller.useDynamicColor,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          scheme.primary,
                          scheme.secondary,
                          scheme.tertiary,
                        ],
                      ),
                    ),
                  ),
                  onTap: () {
                    Haptics.selectionHaptic();
                    controller.setUseDynamicColor(true);
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ...AppPresetTheme.values.map((preset) {
                  final selected =
                      !controller.useDynamicColor &&
                      controller.themePreset == preset;
                  final seed = AppTheme.getSeedColor(preset);
                  return _AccentTile(
                    title: presetLabel(preset, controller),
                    selected: selected,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: seed,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? scheme.primary
                              : scheme.outlineVariant.withValues(alpha: 0.5),
                          width: selected ? 2.5 : 1,
                        ),
                      ),
                    ),
                    onTap: () {
                      Haptics.selectionHaptic();
                      controller.setThemePreset(preset);
                    },
                  );
                }),
              ],
            );
          },
        ),
        const SizedBox(height: 32),
        Text(
          controller.tr('setReminders'),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.75,
          ),
        ),
        const SizedBox(height: 12),
        Column(
          children: [
            SwitchListTile(
              title: Text(controller.tr('setReminderWashDay')),
              subtitle: Text(controller.tr('setReminderDesc')),
              value: controller.remindersEnabled,
              onChanged: (value) {
                Haptics.selectionHaptic();
                controller.setRemindersEnabled(value);
              },
            ),
            if (controller.remindersEnabled) ...[
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.schedule_outlined),
                title: Text(controller.tr('setReminderTime')),
                trailing: Text(
                  controller.reminderTime.format(context),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () async {
                  Haptics.selectionHaptic();
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: controller.reminderTime,
                  );
                  if (picked != null) {
                    controller.setReminderTime(picked);
                  }
                },
              ),
            ],
          ],
        ),
      ],
    );

    final Widget content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppTheme.contentMaxWidth),
        child: list,
      ),
    );

    if (embed) return content;
    return Scaffold(
      appBar: AppBar(title: Text(controller.tr('navSettings'))),
      body: content,
    );
  }
}

class _AccentTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool selected;
  final Widget leading;
  final VoidCallback onTap;

  const _AccentTile({
    required this.title,
    this.subtitle,
    required this.selected,
    required this.leading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: leading,
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: scheme.primary)
          : Icon(Icons.circle_outlined, color: scheme.outline),
      selected: selected,
      selectedColor: scheme.onSurface,
      onTap: onTap,
    );
  }
}
