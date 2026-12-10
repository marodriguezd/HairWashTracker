import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bar chart of the most recent intervals between washes, oldest first.
///
/// Drawn with plain widgets instead of a chart package: the series is a
/// dozen whole-day values, so a row of columns is all the geometry needed
/// and nothing new has to join the dependency list. Only the latest
/// [maxBars] intervals are shown; older history still feeds the statistics
/// themselves, it just stops being drawn.
class IntervalChart extends StatelessWidget {
  /// Oldest-to-newest whole-day intervals, as computed by the statistics.
  final List<int> intervals;

  /// Localized lead-in for the accessibility summary; the chart appends the
  /// shown values to it, so a screen reader hears one sentence describing
  /// the series instead of a dozen disconnected bars.
  final String semanticsPrefix;

  const IntervalChart({
    super.key,
    required this.intervals,
    required this.semanticsPrefix,
  });

  static const int maxBars = 12;
  static const double _barAreaHeight = 96;
  static const double _barSlotWidth = 40;
  static const double _barWidth = 22;

  @override
  Widget build(BuildContext context) {
    final shown = intervals.length <= maxBars
        ? intervals
        : intervals.sublist(intervals.length - maxBars);
    final maxDays = shown.fold(0, math.max);

    // The whole chart collapses into a single semantics node carrying the
    // summary; the bars themselves are visual only.
    return Semantics(
      label: '$semanticsPrefix: ${shown.join(', ')}',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Bars share the available width when they fit and scroll
            // sideways when they do not, so twelve bars never crush into
            // each other on a narrow phone.
            final width =
                math.max(constraints.maxWidth, shown.length * _barSlotWidth);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: width,
                height: _barAreaHeight + 24,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < shown.length; i++)
                      Expanded(
                        child: _buildBar(
                          context,
                          days: shown[i],
                          maxDays: maxDays,
                          isLatest: i == shown.length - 1,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBar(
    BuildContext context, {
    required int days,
    required int maxDays,
    required bool isLatest,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    // A zero-height bar would vanish; intervals are at least one day, but
    // the floor also keeps a one-day bar visible next to a long gap.
    final height =
        maxDays == 0 ? 4.0 : math.max(4.0, _barAreaHeight * days / maxDays);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$days',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
        Container(
          width: _barWidth,
          height: height,
          decoration: BoxDecoration(
            // The latest interval is the one the prediction reacts to, so
            // it takes the tertiary accent while history stays primary.
            color: isLatest ? colorScheme.tertiary : colorScheme.primary,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(4),
            ),
          ),
        ),
      ],
    );
  }
}
