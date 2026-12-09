import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/stats.dart';
import '../cubit/stats_cubit.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StatsCubit>()..load(includeDaily: true),
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.stats)),
        body: BlocBuilder<StatsCubit, StatsState>(
          builder: (context, state) {
            final cubit = context.read<StatsCubit>();
            if (state.status == StatsStatus.loading && state.summary == null) {
              return const AppLoadingView();
            }
            if (state.status == StatsStatus.failure) {
              return AppErrorView(
                message: state.failure?.localizedMessage(context) ?? context.l10n.errorUnknown,
                onRetry: () => cubit.load(includeDaily: true),
              );
            }
            final summary = state.summary!;
            return RefreshIndicator(
              onRefresh: () => cubit.load(includeDaily: true),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  StreakCard(summary: summary),
                  const SizedBox(height: AppSpacing.md),
                  _WordCounts(summary: summary),
                  const SizedBox(height: AppSpacing.lg),
                  _ChartCard(
                    title: context.l10n.reviewsPerDay,
                    values: state.daily.map((d) => d.reviews).toList(),
                    dates: state.daily.map((d) => d.date).toList(),
                    color: context.colors.primary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ChartCard(
                    title: context.l10n.wordsAddedPerDay,
                    values: state.daily.map((d) => d.wordsAdded).toList(),
                    dates: state.daily.map((d) => d.date).toList(),
                    color: context.semantic.success,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Streak hiện tại / dài nhất — dùng ở Trang chủ và màn Thống kê.
class StreakCard extends StatelessWidget {
  const StreakCard({required this.summary, super.key});

  final StatsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final active = summary.studiedToday;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              Icons.local_fire_department,
              size: 48,
              color: active ? context.semantic.streak : context.colors.outline,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.streakDays(summary.currentStreak), style: context.textTheme.titleLarge),
                  Text(
                    active ? l10n.studiedTodayKeepGoing : l10n.notStudiedToday,
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text('${summary.longestStreak}', style: context.textTheme.titleMedium),
                Text(l10n.longestStreak, style: context.textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WordCounts extends StatelessWidget {
  const _WordCounts({required this.summary});

  final StatsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (l10n.totalWords, summary.totalWords, context.colors.onSurface),
      (l10n.statusMature, summary.matureWords, context.semantic.success),
      (l10n.statusReview, summary.reviewWords, context.colors.primary),
      (l10n.statusLearning, summary.learningWords, context.semantic.warning),
      (l10n.statusNew, summary.newWords, context.colors.outline),
    ];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (label, value, color) in items)
          SizedBox(
            width: (MediaQuery.sizeOf(context).width - AppSpacing.md * 2 - AppSpacing.sm * 2) / 3,
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                  horizontal: AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    Text(
                      '$value',
                      style: context.textTheme.headlineSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(label, textAlign: TextAlign.center, style: context.textTheme.labelSmall),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.values,
    required this.dates,
    required this.color,
  });

  final String title;
  final List<int> values;
  final List<DateTime> dates;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<int>(0, math.max);
    final total = values.fold<int>(0, (a, b) => a + b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: context.textTheme.titleSmall)),
                Text(context.l10n.totalLabel(total), style: context.textTheme.labelMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  maxY: math.max(4, maxValue * 1.2).toDouble(),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                        '${dates[group.x].day}/${dates[group.x].month}\n${rod.toY.toInt()}',
                        TextStyle(color: context.colors.onInverseSurface, fontSize: 12),
                      ),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (v, meta) => _axisLabel(context, meta, v),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= dates.length || (dates.length - 1 - i) % 7 != 0) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              '${dates[i].day}/${dates[i].month}',
                              style: context.textTheme.labelSmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (final (i, v) in values.indexed)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: v.toDouble(),
                            color: color,
                            width: 6,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _axisLabel(BuildContext context, TitleMeta meta, double value) {
    if (value != value.roundToDouble() || value == meta.max) return const SizedBox.shrink();
    return SideTitleWidget(
      meta: meta,
      child: Text(value.toInt().toString(), style: context.textTheme.labelSmall),
    );
  }
}
