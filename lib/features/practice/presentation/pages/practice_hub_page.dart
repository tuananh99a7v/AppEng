import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_ext.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/practice.dart';

/// Tab "Luyện tập": công cụ (tra từ, ngữ pháp) + bài tập tạo từ kho từ.
class PracticeHubPage extends StatelessWidget {
  const PracticeHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.practice)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SearchBar(
            hintText: l10n.lookupHint,
            leading: const Icon(Icons.search),
            textInputAction: TextInputAction.search,
            onSubmitted: (term) {
              if (term.trim().isNotEmpty) context.push(AppRoutes.lookup(term.trim()));
            },
            onTap: null,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.toolsSection, style: context.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          _HubTile(
            icon: Icons.manage_search,
            title: l10n.lookupTitle,
            subtitle: l10n.lookupDesc,
            onTap: () => context.push(AppRoutes.lookup()),
          ),
          _HubTile(
            icon: Icons.spellcheck,
            title: l10n.grammarTitle,
            subtitle: l10n.grammarDesc,
            onTap: () => context.push(AppRoutes.grammar),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.exercises, style: context.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          _HubTile(
            icon: Icons.edit_note,
            title: l10n.exerciseCloze,
            subtitle: l10n.exerciseClozeDesc,
            onTap: () => context.push(AppRoutes.practiceSession(PracticeType.cloze.name)),
          ),
          _HubTile(
            icon: Icons.draw_outlined,
            title: l10n.exerciseSentence,
            subtitle: l10n.exerciseSentenceDesc,
            onTap: () => context.push(AppRoutes.practiceSession(PracticeType.sentence.name)),
          ),
          _HubTile(
            icon: Icons.translate,
            title: l10n.exerciseTranslation,
            subtitle: l10n.exerciseTranslationDesc,
            onTap: () => context.push(AppRoutes.practiceSession(PracticeType.translation.name)),
          ),
        ],
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: context.colors.primaryContainer,
          foregroundColor: context.colors.onPrimaryContainer,
          child: Icon(icon),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
