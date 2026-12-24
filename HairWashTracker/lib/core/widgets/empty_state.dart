import 'package:material_ui/material_ui.dart';

import '../../utils/haptics.dart';
import 'localized_text.dart';

/// Placeholder shown when the statistics have nothing to summarize yet.
///
/// One primitive covers the only empty state the app renders: no washes at all,
/// with an optional action that takes the user to the calendar.
class EmptyState extends StatelessWidget {
  final String? title;
  final String? message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  /// Creates the empty state for a history without any wash.
  factory EmptyState.noWashes(BuildContext context, {VoidCallback? onAddWash}) {
    return EmptyState(
      title: localizedOrFallback(
        context,
        (s) => s.emptyNoWashes,
        'No Washes Yet',
      ),
      message: localizedOrFallback(
        context,
        (s) => s.emptyNoWashesMsg,
        'Start tracking your hair wash routine to see your progress here.',
      ),
      icon: Icons.water_drop_outlined,
      actionLabel: onAddWash != null
          ? localizedOrFallback(
              context,
              (s) => s.emptyAddFirst,
              'Add First Wash',
            )
          : null,
      onAction: onAddWash,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveIcon = icon ?? Icons.inbox_outlined;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SoftIllustration(icon: effectiveIcon),
            const SizedBox(height: 32),
            if (title != null)
              Text(
                title!,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
            if (title != null && message != null) const SizedBox(height: 12),
            if (message != null)
              Text(
                message!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 32),
            if (actionLabel != null && onAction != null)
              // The call to action is a stock tonal button: the hand-
              // rolled Card + InkWell it replaces gave the action no
              // button semantics and a ripple smaller than its own
              // visible surface (the padding sat outside the InkWell).
              FilledButton.tonalIcon(
                onPressed: () {
                  Haptics.mediumHaptic();
                  onAction!();
                },
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(actionLabel!),
              ),
          ],
        ),
      ),
    );
  }
}

class _SoftIllustration extends StatelessWidget {
  final IconData icon;

  const _SoftIllustration({required this.icon});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(70)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 48, color: colorScheme.onPrimaryContainer),
        ),
      ),
    );
  }
}
