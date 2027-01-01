import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import 'stats_view_model.dart';
import '../../l10n/app_localizations.dart';
import '../../domain/models/prediction_result.dart';
import '../../domain/models/wash_event.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/section_header.dart';
import 'focused_month_label.dart';
import '../../core/widgets/frosted_navigation_bar.dart';
import 'interval_chart.dart';

class StatsPage extends StatelessWidget {
  final bool embed;

  /// Invoked by the empty state so the shell can switch to the calendar.
  final VoidCallback? onAddWash;

  const StatsPage({super.key, this.embed = false, this.onAddWash});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Embedded, this page scrolls under the shell's floating navigation
    // island, so its lists need extra room at the end for the last item
    // to clear the bar; the standalone route keeps the plain padding.
    final listPadding = EdgeInsets.fromLTRB(
      AppTheme.spacingScreen,
      AppTheme.spacingScreen,
      AppTheme.spacingScreen,
      AppTheme.spacingScreen + (embed ? frostedNavigationBarClearance : 0),
    );

    Widget content = SafeArea(
      child: Consumer<StatsViewModel>(
        builder: (context, stats, child) {
          final strings = AppLocalizations.of(context)!;
          if (stats.totalWashes == 0) {
            return Center(
              child: SingleChildScrollView(
                padding: listPadding,
                child: EmptyState.noWashes(context, onAddWash: onAddWash),
              ),
            );
          }

          final nextWash = stats.nextRecommendedWashDate;
          // The prediction date is user-facing, so it follows the active UI
          // language instead of intl's default English locale.
          final nextWashStr = nextWash != null
              ? DateFormat.MMMEd(
                  Localizations.localeOf(context).toLanguageTag(),
                ).format(nextWash)
              : strings.statsKeepLogging;
          final dueLabel = nextWash != null
              ? _dueLabel(strings, nextWash)
              : null;
          final confidenceStr = switch (stats.predictionConfidence) {
            PredictionConfidence.low => strings.confLow,
            PredictionConfidence.medium => strings.confMedium,
            PredictionConfidence.high => strings.confHigh,
          };
          final confidenceIcon = switch (stats.predictionConfidence) {
            PredictionConfidence.low => Icons.signal_cellular_alt_1_bar_rounded,
            PredictionConfidence.medium =>
              Icons.signal_cellular_alt_2_bar_rounded,
            PredictionConfidence.high => Icons.signal_cellular_alt_rounded,
          };
          final streaks = stats.washStreaks;
          final trendStr = stats.trendSlope > 0.2
              ? strings.trendUp
              : stats.trendSlope < -0.2
              ? strings.trendDown
              : strings.trendFlat;
          final trendIcon = stats.trendSlope > 0.2
              ? Icons.trending_up_rounded
              : stats.trendSlope < -0.2
              ? Icons.trending_down_rounded
              : Icons.trending_flat_rounded;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.contentMaxWidth,
              ),
              child: ListView(
                padding: listPadding,
                children: [
                  _NextWashCard(
                    title: strings.statsNextWash,
                    nextWashLabel: nextWashStr,
                    dueLabel: dueLabel,
                    confidenceLabel: confidenceStr,
                    confidenceIcon: confidenceIcon,
                    description: strings.statsCalcDesc,
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(strings.statsCadence),
                  const SizedBox(height: 8),
                  _MetricTileRow(
                    left: _MetricTile(
                      title: strings.statsInterval,
                      value: '${stats.adaptiveInterval.toStringAsFixed(1)} d',
                      icon: Icons.timelapse_rounded,
                      color: colorScheme.primary,
                      subtitle: strings.statsEwma,
                    ),
                    right: _MetricTile(
                      title: strings.statsTrend,
                      value: trendStr,
                      icon: trendIcon,
                      color: colorScheme.secondary,
                      subtitle: strings.statsRecentPace,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _MetricTileRow(
                    left: _MetricTile(
                      title: strings.statsAverage,
                      value: _formatInterval(
                        stats.averageInterval,
                        stats.totalWashes,
                      ),
                      icon: Icons.functions_rounded,
                      color: colorScheme.tertiary,
                    ),
                    right: _MetricTile(
                      title: strings.statsMedian,
                      value: _formatInterval(
                        stats.medianInterval,
                        stats.totalWashes,
                      ),
                      icon: Icons.horizontal_rule_rounded,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _MetricTileRow(
                    left: _MetricTile(
                      title: strings.statsCurrentStreak,
                      value: '${streaks.current}',
                      icon: Icons.whatshot_rounded,
                      color: colorScheme.tertiary,
                      subtitle: strings.statsStreakUnit,
                    ),
                    right: _MetricTile(
                      title: strings.statsBestStreak,
                      value: '${streaks.best}',
                      icon: Icons.emoji_events_rounded,
                      color: colorScheme.secondary,
                      subtitle: strings.statsStreakUnit,
                    ),
                  ),
                  // One interval is a single number, not a series: the
                  // chart only appears once two gaps can be compared.
                  if (stats.intervalHistory.length >= 2) ...[
                    const SizedBox(height: 24),
                    SectionHeader(strings.statsIntervalChart),
                    const SizedBox(height: 8),
                    _IntervalChartCard(
                      intervals: stats.intervalHistory,
                      semanticsPrefix: strings.statsIntervalsSummary,
                    ),
                  ],
                  const SizedBox(height: 24),
                  SectionHeader(strings.statsVolume),
                  const SizedBox(height: 8),
                  _VolumeCard(
                    totalWashes: stats.totalWashes,
                    currentWeekWashes: stats.currentWeekWashes,
                    currentMonthWashes: stats.currentMonthWashes,
                    allTimeLabel: strings.statsAllTime,
                    thisWeekLabel: strings.statsThisWeek,
                    thisMonthLabel: focusedMonthLabel(
                      context,
                      stats.focusedDay,
                      strings.statsThisMonth,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(strings.statsTreatedSection),
                  const SizedBox(height: 8),
                  _TreatedCard(
                    treatedCount: stats.treatedWashCount,
                    averageInterval: stats.averageTreatedInterval,
                    totalLabel: strings.statsTreatedTotal,
                    intervalLabel: strings.statsTreatedInterval,
                    lastLabel: strings.statsTreatedLast,
                    lastValue: _treatedLastLabel(
                      strings,
                      stats.lastTreatedWashDate,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (embed) return content;
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.pageStatistics)),
      body: content,
    );
  }

  /// A single wash has no interval; rendering `0.0 d` would read as daily
  /// washing, so the tiles stay blank until a second wash exists.
  static String _formatInterval(double days, int washCount) =>
      washCount < 2 ? '—' : '${days.toStringAsFixed(1)} d';

  /// Relative phrasing for the next-wash date, counted in civil days so a
  /// DST switch cannot make tomorrow read as today (or the reverse).
  static String _dueLabel(AppLocalizations strings, DateTime nextWash) {
    final now = DateTime.now();
    final days = civilDayDiff(now, nextWash);
    if (days <= 0) return strings.statsDueToday;
    if (days == 1) return strings.statsDueTomorrow;
    return strings.statsDueInDays(days);
  }

  /// Relative phrasing for the last treated wash, counted in civil days
  /// like [_dueLabel]. A history without one reads as a dash, not a date.
  static String _treatedLastLabel(AppLocalizations strings, DateTime? last) {
    if (last == null) return '—';
    final days = civilDayDiff(last, DateTime.now());
    if (days <= 0) return strings.statsTreatedToday;
    if (days == 1) return strings.statsTreatedYesterday;
    return strings.statsTreatedDaysAgo(days);
  }
}

/// The hero card at the top of the page: when the next wash is due, how
/// that reads relative to today, and how much to trust the prediction.
class _NextWashCard extends StatelessWidget {
  final String title;
  final String nextWashLabel;
  final String? dueLabel;
  final String confidenceLabel;
  final IconData confidenceIcon;
  final String description;

  const _NextWashCard({
    required this.title,
    required this.nextWashLabel,
    required this.dueLabel,
    required this.confidenceLabel,
    required this.confidenceIcon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer.withValues(
                      alpha: 0.8,
                    ),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        confidenceIcon,
                        size: 16,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        confidenceLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              nextWashLabel,
              style: textTheme.headlineMedium?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (dueLabel != null) ...[
              const SizedBox(height: 4),
              Text(
                dueLabel!,
                style: textTheme.titleSmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              description,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of two metric tiles sharing the width, with the fixed gap
/// between them — the one layout every metric row on this page uses.
class _MetricTileRow extends StatelessWidget {
  final Widget left;
  final Widget right;

  const _MetricTileRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }
}

/// One metric in the two-column rows: a titled value with an icon, plus
/// an optional subtitle naming the method behind the number.
class _MetricTile extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;

  const _MetricTile({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The interval chart in its card, as it appears under its section
/// header once the history holds at least two gaps.
class _IntervalChartCard extends StatelessWidget {
  final List<int> intervals;
  final String semanticsPrefix;

  const _IntervalChartCard({
    required this.intervals,
    required this.semanticsPrefix,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: IntervalChart(
          intervals: intervals,
          semanticsPrefix: semanticsPrefix,
        ),
      ),
    );
  }
}

/// The volume card: all-time, this-week and this-month wash counts in
/// three columns separated by hairline dividers.
class _VolumeCard extends StatelessWidget {
  final int totalWashes;
  final int currentWeekWashes;
  final int currentMonthWashes;
  final String allTimeLabel;
  final String thisWeekLabel;
  final String thisMonthLabel;

  const _VolumeCard({
    required this.totalWashes,
    required this.currentWeekWashes,
    required this.currentMonthWashes,
    required this.allTimeLabel,
    required this.thisWeekLabel,
    required this.thisMonthLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          children: [
            Expanded(
              child: _VolumeColumn(count: totalWashes, label: allTimeLabel),
            ),
            const _VolumeDivider(),
            Expanded(
              child: _VolumeColumn(
                count: currentWeekWashes,
                label: thisWeekLabel,
              ),
            ),
            const _VolumeDivider(),
            Expanded(
              child: _VolumeColumn(
                count: currentMonthWashes,
                label: thisMonthLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The hairline between two volume columns — one definition, so the
/// separators in the card can never drift apart.
class _VolumeDivider extends StatelessWidget {
  const _VolumeDivider();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 40,
      width: 1,
      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
    );
  }
}

/// One count in the volume card: the number over its period label.
class _VolumeColumn extends StatelessWidget {
  final int count;
  final String label;

  const _VolumeColumn({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(
          '$count',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The treated-wash card (design decision 6): count, average gap and
/// last one, in the volume card's three-column shape. The average reads
/// as a dash until a second treated wash exists — a single one has no
/// gap, and printing the calculator's 0.0 would claim a daily rhythm.
class _TreatedCard extends StatelessWidget {
  final int treatedCount;
  final double averageInterval;
  final String totalLabel;
  final String intervalLabel;
  final String lastLabel;
  final String lastValue;

  const _TreatedCard({
    required this.treatedCount,
    required this.averageInterval,
    required this.totalLabel,
    required this.intervalLabel,
    required this.lastLabel,
    required this.lastValue,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          children: [
            Expanded(
              child: _TreatedColumn(value: '$treatedCount', label: totalLabel),
            ),
            const _VolumeDivider(),
            Expanded(
              child: _TreatedColumn(
                value: StatsPage._formatInterval(averageInterval, treatedCount),
                label: intervalLabel,
              ),
            ),
            const _VolumeDivider(),
            Expanded(
              child: _TreatedColumn(value: lastValue, label: lastLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// One figure in the treated card: the value over its label, styled
/// exactly like a volume column so the two cards read as one family.
class _TreatedColumn extends StatelessWidget {
  final String value;
  final String label;

  const _TreatedColumn({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(
          value,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
