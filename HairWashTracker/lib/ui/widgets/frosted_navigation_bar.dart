import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Extra bottom room an embedded page needs at the end of its scrollable
/// content so the last item can scroll fully clear of the floating bar:
/// the bar's height plus its bottom margin, with a little air on top.
const double frostedNavigationBarClearance = 88.0;

/// The compact bottom navigation as a floating frosted-glass island,
/// following Project Mountain's navigation treatment adapted to this
/// app: a stock [NavigationBar] with a transparent background rides
/// inside a rounded island that blurs whatever scrolls beneath it
/// (the shell sets `extendBody`, so content passes under the island).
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
  static const double _barHeight = 72.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final tintAlpha = reduceMotion ? 1.0 : (isDark ? 0.60 : 0.76);

    final bar = MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: NavigationBar(
        height: _barHeight,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: destinations,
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
