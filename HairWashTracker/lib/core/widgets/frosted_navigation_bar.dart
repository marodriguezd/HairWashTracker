import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Extra bottom room an embedded page needs at the end of its scrollable
/// content so the last item can scroll fully clear of the floating bar:
/// the bar's height plus its bottom margin, with a little air on top.
const double frostedNavigationBarClearance = 88.0;

/// Padding for a page's scrolling content: the house screen inset on
/// every side, with the bottom extended by
/// [frostedNavigationBarClearance] when the page is embedded under
/// the shell's floating island, so the last item can scroll fully
/// clear of the bar; a standalone route keeps the plain inset on
/// every side. One shared shape because the embedded pages used to
/// copy the same fromLTRB by hand.
EdgeInsets pageListPadding({required bool embed}) => EdgeInsets.fromLTRB(
  AppTheme.spacingScreen,
  AppTheme.spacingScreen,
  AppTheme.spacingScreen,
  AppTheme.spacingScreen + (embed ? frostedNavigationBarClearance : 0),
);

/// The compact bottom navigation as a floating frosted-glass island,
/// following Project Mountain's navigation treatment adapted to this
/// app: the island blurs whatever scrolls beneath it (the shell sets
/// `extendBody`, so content passes under the island), and inside it the
/// selected destination is not Material's small oval pill but a filled
/// rounded block that takes up its whole segment — icon and label
/// inside it — the way Mountain's bar marks the current section.
/// Unselected destinations show icon and label with no fill, in the
/// scheme's variant tone.
///
/// The tint is the scheme's `surfaceContainer` at the alpha Mountain
/// uses for its glass (0.60 dark, 0.76 light), so every preset and the
/// dynamic scheme frost in their own color. A hairline border in
/// `outlineVariant` separates the island from the content behind it;
/// this app forbids shadow-based elevation in `lib/`, so the blur and
/// the hairline carry the separation on their own.
///
/// When the system asks for reduced motion, the backdrop blur is
/// dropped and the tint goes fully opaque: a static glass pane would
/// still sample a live backdrop the user asked the system to calm.
///
/// The bar owns its colors: it reads the [ColorScheme] directly and
/// no NavigationBarTheme feeds it (the theme entry was removed with
/// this note — the stock NavigationBar is never instantiated in
/// this app, so its theme governed nothing).
class FrostedNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  const FrostedNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  static const double _islandRadius = 28.0;

  /// Mountain's bar height; its selected block fills it edge to edge
  /// but for a few dp of air, which the segment padding reproduces.
  static const double _barHeight = 64.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final tintAlpha = reduceMotion ? 1.0 : (isDark ? 0.60 : 0.76);

    final bar = MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: SizedBox(
        height: _barHeight,
        child: Row(
          children: [
            for (var i = 0; i < destinations.length; i++)
              Expanded(
                child: _DestinationSegment(
                  destination: destinations[i],
                  selected: i == selectedIndex,
                  onTap: () => onDestinationSelected(i),
                ),
              ),
          ],
        ),
      ),
    );

    final tinted = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer.withValues(alpha: tintAlpha),
        borderRadius: BorderRadius.circular(_islandRadius),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
          width: 0.5,
        ),
      ),
      child: bar,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_islandRadius),
          child: reduceMotion
              ? tinted
              : BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: tinted,
                ),
        ),
      ),
    );
  }
}

/// One destination's segment of the island. The selected segment is a
/// filled squircle block in the scheme's primary container pair that
/// spans the segment (a few dp of air on each side); the rest are bare
/// icon-and-label columns. Every destination keeps the same geometry,
/// so the block reads as the segment itself lighting up rather than a
/// badge pasted over one icon.
class _DestinationSegment extends StatelessWidget {
  final NavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;

  const _DestinationSegment({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  static const double _blockRadius = 18.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final contentColor = selected
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Material(
          color: selected ? scheme.primaryContainer : Colors.transparent,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(_blockRadius),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconTheme(
                    data: IconThemeData(color: contentColor, size: 24),
                    child: selected
                        ? (destination.selectedIcon ?? destination.icon)
                        : destination.icon,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    destination.label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: contentColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
