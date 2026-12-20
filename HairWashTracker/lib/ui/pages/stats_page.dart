import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../features/stats/stats_view_model.dart';
import '../../models/prediction_result.dart';
import '../../models/wash_event.dart';
import '../../utils/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/focused_month_label.dart';
import '../widgets/frosted_navigation_bar.dart';
import '../widgets/interval_chart.dart';

class StatsPage extends StatelessWidget {
  final bool embed;

  /// Invoked by the empty state so the shell can switch to the calendar.
  final VoidCallback? onAddWash;

  const StatsPage({super.key, this.embed = false, this.onAddWash});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
              : stats.tr('statsKeepLogging');
          final dueLabel = nextWash != null ? _dueLabel(stats, nextWash) : null;
          final confidenceStr = switch (stats.predictionConfidence) {
            PredictionConfidence.low => stats.tr('confLow'),
            PredictionConfidence.medium => stats.tr('confMedium'),
            PredictionConfidence.high => stats.tr('confHigh'),
          };
          final confidenceIcon = switch (stats.predictionConfidence) {
            PredictionConfidence.low => Icons.signal_cellular_alt_1_bar_rounded,
            PredictionConfidence.medium =>
              Icons.signal_cellular_alt_2_bar_rounded,
            PredictionConfidence.high => Icons.signal_cellular_alt_rounded,
          };
          final streaks = stats.washStreaks;
          final trendStr = stats.trendSlope > 0.2
              ? stats.tr('trendUp')
              : stats.trendSlope < -0.2
              ? stats.tr('trendDown')
              : stats.tr('trendFlat');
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
                  Card(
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
                                stats.tr('statsNextWash'),
                                style: textTheme.labelLarge?.copyWith(
                                  color: colorScheme.onPrimaryContainer
                                      .withValues(alpha: 0.8),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusButton,
                                  ),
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
                                      confidenceStr,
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
                            nextWashStr,
                            style: textTheme.headlineMedium?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (dueLabel != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              dueLabel,
                              style: textTheme.titleSmall?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            stats.tr('statsCalcDesc'),
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onPrimaryContainer.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    stats.tr('statsCadence'),
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.75,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          context,
                          title: stats.tr('statsInterval'),
                          value:
                              '${stats.adaptiveInterval.toStringAsFixed(1)} d',
                          icon: Icons.timelapse_rounded,
                          color: colorScheme.primary,
                          subtitle: stats.tr('statsEwma'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricTile(
                          context,
                          title: stats.tr('statsTrend'),
                          value: trendStr,
                          icon: trendIcon,
                          color: colorScheme.secondary,
                          subtitle: stats.tr('statsRecentPace'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          context,
                          title: stats.tr('statsAverage'),
                          value: _formatInterval(
                            stats.averageInterval,
                            stats.totalWashes,
                          ),
                          icon: Icons.functions_rounded,
                          color: colorScheme.tertiary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricTile(
                          context,
                          title: stats.tr('statsMedian'),
                          value: _formatInterval(
                            stats.medianInterval,
                            stats.totalWashes,
                          ),
                          icon: Icons.horizontal_rule_rounded,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          context,
                          title: stats.tr('statsCurrentStreak'),
                          value: '${streaks.current}',
                          icon: Icons.whatshot_rounded,
                          color: colorScheme.tertiary,
                          subtitle: stats.tr('statsStreakUnit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricTile(
                          context,
                          title: stats.tr('statsBestStreak'),
                          value: '${streaks.best}',
                          icon: Icons.emoji_events_rounded,
                          color: colorScheme.secondary,
                          subtitle: stats.tr('statsStreakUnit'),
                        ),
                      ),
                    ],
                  ),
                  // One interval is a single number, not a series: the
                  // chart only appears once two gaps can be compared.
                  if (stats.intervalHistory.length >= 2) ...[
                    const SizedBox(height: 24),
                    Text(
                      stats.tr('statsIntervalChart'),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.75,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      color: colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusCard,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: IntervalChart(
                          intervals: stats.intervalHistory,
                          semanticsPrefix: stats.tr('statsIntervalsSummary'),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    stats.tr('statsVolume'),
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.75,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    color: colorScheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildVolumeColumn(
                              context,
                              count: stats.totalWashes,
                              label: stats.tr('statsAllTime'),
                            ),
                          ),
                          Container(
                            height: 40,
                            width: 1,
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          Expanded(
                            child: _buildVolumeColumn(
                              context,
                              count: stats.currentWeekWashes,
                              label: stats.tr('statsThisWeek'),
                            ),
                          ),
                          Container(
                            height: 40,
                            width: 1,
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          Expanded(
                            child: _buildVolumeColumn(
                              context,
                              count: stats.currentMonthWashes,
                              label: focusedMonthLabel(
                                context,
                                stats.focusedDay,
                                stats.tr('statsThisMonth'),
                              ),
                            ),
                          ),
                        ],
                      ),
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
      appBar: AppBar(
        title: Text(
          Provider.of<StatsViewModel>(
            context,
            listen: false,
          ).tr('pageStatistics'),
        ),
      ),
      body: content,
    );
  }

  /// A single wash has no interval; rendering `0.0 d` would read as daily
  /// washing, so the tiles stay blank until a second wash exists.
  static String _formatInterval(double days, int washCount) =>
      washCount < 2 ? '—' : '${days.toStringAsFixed(1)} d';

  /// Relative phrasing for the next-wash date, counted in civil days so a
  /// DST switch cannot make tomorrow read as today (or the reverse).
  static String _dueLabel(StatsViewModel stats, DateTime nextWash) {
    final now = DateTime.now();
    final days = civilDayDiff(now, nextWash);
    if (days <= 0) return stats.tr('statsDueToday');
    if (days == 1) return stats.tr('statsDueTomorrow');
    return stats.tr('statsDueInDays').replaceAll('{days}', '$days');
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required String title,
    required String value,
    String? subtitle,
    required IconData icon,
    required Color color,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      ),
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
                subtitle,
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

  Widget _buildVolumeColumn(
    BuildContext context, {
    required int count,
    required String label,
  }) {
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
