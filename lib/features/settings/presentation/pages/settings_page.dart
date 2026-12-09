import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../cubit/learning_settings_cubit.dart';
import '../cubit/settings_cubit.dart';

/// Số từ mới mỗi ngày, giới hạn lượt ôn, giờ bắt đầu ngày học (lưu trên server).
class _LearningSettingsSection extends StatelessWidget {
  const _LearningSettingsSection();

  static const _newPerDay = [0, 5, 10, 15, 20, 30, 50];
  static const _maxReviews = [50, 100, 200, 300, 500, 1000];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<LearningSettingsCubit, LearningSettingsState>(
      listener: (context, state) {
        if (state is LearningSettingsLoaded && state.failure != null) {
          context.showSnackBar(state.failure!.localizedMessage(context), isError: true);
        }
      },
      builder: (context, state) {
        final cubit = context.read<LearningSettingsCubit>();
        return switch (state) {
          LearningSettingsLoading() => const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(child: CircularProgressIndicator()),
          ),
          LearningSettingsError(:final failure) => ListTile(
            title: Text(failure.localizedMessage(context)),
            trailing: TextButton(onPressed: cubit.load, child: Text(l10n.retry)),
          ),
          LearningSettingsLoaded(:final settings) => Column(
            children: [
              _NumberTile(
                title: l10n.newCardsPerDay,
                value: settings.newCardsPerDay,
                options: _withCurrent(_newPerDay, settings.newCardsPerDay),
                onChanged: (v) => cubit.update((s) => s.copyWith(newCardsPerDay: v)),
              ),
              _NumberTile(
                title: l10n.maxReviewsPerDay,
                value: settings.maxReviewsPerDay,
                options: _withCurrent(_maxReviews, settings.maxReviewsPerDay),
                onChanged: (v) => cubit.update((s) => s.copyWith(maxReviewsPerDay: v)),
              ),
              _NumberTile(
                title: l10n.dayStartHour,
                subtitle: l10n.dayStartHourHint,
                value: settings.dayStartHour,
                options: List.generate(24, (i) => i),
                format: (h) => '${h.toString().padLeft(2, '0')}:00',
                onChanged: (v) => cubit.update((s) => s.copyWith(dayStartHour: v)),
              ),
            ],
          ),
        };
      },
    );
  }

  static List<int> _withCurrent(List<int> options, int current) =>
      options.contains(current) ? options : ([...options, current]..sort());
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.subtitle,
    this.format,
  });

  final String title;
  final String? subtitle;
  final int value;
  final List<int> options;
  final ValueChanged<int> onChanged;
  final String Function(int)? format;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: DropdownButton<int>(
        value: value,
        underline: const SizedBox.shrink(),
        items: [
          for (final o in options) DropdownMenuItem(value: o, child: Text(format?.call(o) ?? '$o')),
        ],
        onChanged: (v) {
          if (v != null && v != value) onChanged(v);
        },
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final settings = context.watch<SettingsCubit>().state;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (user != null)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(user.isAdministrator ? Icons.admin_panel_settings : Icons.person),
                ),
                title: Text(l10n.hello(user.displayName)),
                subtitle: Text(
                  [user.email, if (user.roles.isNotEmpty) user.roles.join(', ')].join('\n'),
                ),
                isThreeLine: user.roles.isNotEmpty,
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.learning, style: context.textTheme.titleMedium),
          BlocProvider(
            create: (_) => getIt<LearningSettingsCubit>()..load(),
            child: const _LearningSettingsSection(),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.theme, style: context.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                icon: const Icon(Icons.brightness_auto),
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: const Icon(Icons.light_mode),
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: const Icon(Icons.dark_mode),
                label: Text(l10n.themeDark),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => context.read<SettingsCubit>().changeTheme(s.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.language, style: context.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'vi', label: Text('Tiếng Việt')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {settings.locale.languageCode},
            onSelectionChanged: (s) => context.read<SettingsCubit>().changeLocale(Locale(s.first)),
          ),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton.icon(
            onPressed: () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
            icon: const Icon(Icons.logout),
            label: Text(l10n.logout),
          ),
        ],
      ),
    );
  }
}
