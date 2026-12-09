import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../auth/domain/entities/permissions.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/widgets/permission_gate.dart';
import '../../../review/domain/entities/review.dart';
import '../../../review/presentation/widgets/review_labels.dart';
import '../../../stats/domain/stats.dart';
import '../../../stats/presentation/cubit/stats_cubit.dart';
import '../../../stats/presentation/pages/stats_page.dart';

/// Trang chủ: việc cần làm hôm nay, streak, bắt đầu ôn theo từng kiểu.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<StatsCubit>()..load(), child: const _HomeView());
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _go(BuildContext context, String location) async {
    final changed = await context.push<bool>(location);
    if (changed == true && context.mounted) await context.read<StatsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = context.select((AuthBloc bloc) => bloc.state.user);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.home)),
      body: BlocBuilder<StatsCubit, StatsState>(
        builder: (context, state) {
          final cubit = context.read<StatsCubit>();
          final summary = state.summary;
          if (summary == null) {
            return state.status == StatsStatus.failure
                ? AppErrorView(
                    message: state.failure!.localizedMessage(context),
                    onRetry: cubit.load,
                  )
                : const AppLoadingView();
          }
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (user != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Text(l10n.hello(user.displayName), style: context.textTheme.titleMedium),
                  ),
                _TodayCard(
                  summary: summary,
                  onStart: (mode) => _go(context, AppRoutes.review(mode.name)),
                ),
                const SizedBox(height: AppSpacing.md),
                StreakCard(summary: summary),
                const SizedBox(height: AppSpacing.md),
                PermissionGate(
                  permission: Permissions.vocabularyCreate,
                  child: OutlinedButton.icon(
                    onPressed: () => _go(context, AppRoutes.newWord),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addWord),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.summary, required this.onStart});

  final StatsSummary summary;
  final ValueChanged<ReviewMode> onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nothingLeft = summary.todayRemaining == 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.today, style: context.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                _Counter(
                  label: l10n.dueToday,
                  value: summary.dueToday,
                  color: context.colors.primary,
                ),
                _Counter(
                  label: l10n.newToday,
                  value: summary.newAvailableToday,
                  color: context.semantic.success,
                ),
                _Counter(
                  label: l10n.reviewedToday,
                  value: summary.reviewedToday,
                  color: context.colors.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (nothingLeft)
              Text(
                summary.totalWords == 0 ? l10n.noWordsYet : l10n.allDoneToday,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium,
              )
            else ...[
              FilledButton.icon(
                onPressed: () => onStart(ReviewMode.flashcard),
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.startReview),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.sm,
                children: [
                  for (final mode in ReviewMode.values.skip(1))
                    ActionChip(
                      avatar: Icon(mode.icon, size: 18),
                      label: Text(mode.label(context)),
                      onPressed: () => onStart(mode),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: context.textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(label, style: context.textTheme.labelMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
