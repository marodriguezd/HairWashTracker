import 'package:material_ui/material_ui.dart';

/// The title of a modal bottom sheet: the theme's large title,
/// semibold, in the surface's foreground color.
///
/// One shared widget because both sheets used to copy the same
/// copyWith by hand; pinning the style here keeps every sheet's
/// heading in step, the same reason SectionHeader exists for
/// section labels.
class SheetTitle extends StatelessWidget {
  final String text;

  const SheetTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}
