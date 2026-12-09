import 'package:flutter/material.dart';

import '../../../../core/extensions/context_ext.dart';
import '../../domain/entities/word.dart';

extension LearningStatusL10n on LearningStatus {
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      LearningStatus.newWord => l10n.statusNew,
      LearningStatus.learning => l10n.statusLearning,
      LearningStatus.review => l10n.statusReview,
      LearningStatus.mature => l10n.statusMature,
    };
  }

  Color color(BuildContext context) {
    final colors = context.colors;
    return switch (this) {
      LearningStatus.newWord => colors.outline,
      LearningStatus.learning => context.semantic.warning,
      LearningStatus.review => colors.primary,
      LearningStatus.mature => context.semantic.success,
    };
  }
}

class LearningStatusChip extends StatelessWidget {
  const LearningStatusChip(this.status, {super.key});

  final LearningStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.color(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label(context),
        style: context.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// "resilient  adj.  /rɪˈzɪl.i.ənt/"
class WordHeadline extends StatelessWidget {
  const WordHeadline({
    required this.term,
    required this.partOfSpeech,
    this.ipa,
    this.style,
    super.key,
  });

  final String term;
  final PartOfSpeech partOfSpeech;
  final String? ipa;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(color: context.colors.onSurfaceVariant);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: term,
            style: style ?? context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (partOfSpeech != PartOfSpeech.other)
            TextSpan(
              text: '  ${partOfSpeech.abbreviation}',
              style: muted?.copyWith(fontStyle: FontStyle.italic),
            ),
          if (ipa != null && ipa!.isNotEmpty) TextSpan(text: '  $ipa', style: muted),
        ],
      ),
    );
  }
}
