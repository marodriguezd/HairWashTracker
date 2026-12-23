import 'package:material_ui/material_ui.dart';

/// The small primary label that opens a settings or stats section.
///
/// One shared widget because the seven call sites used to copy the
/// same copyWith by hand — and had already drifted from the text
/// theme's labelSmall (w600 at 0.8 tracking) to the rendered house
/// header pinned here (w500 at 0.75), with nothing keeping the copies
/// in step.
class SectionHeader extends StatelessWidget {
  final String text;

  const SectionHeader(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.75,
      ),
    );
  }
}
