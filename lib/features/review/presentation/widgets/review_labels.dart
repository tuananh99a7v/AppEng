import 'package:flutter/material.dart';

import '../../../../core/extensions/context_ext.dart';
import '../../domain/entities/review.dart';

extension ReviewModeL10n on ReviewMode {
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      ReviewMode.flashcard => l10n.modeFlashcard,
      ReviewMode.choice => l10n.modeChoice,
      ReviewMode.typing => l10n.modeTyping,
      ReviewMode.dictation => l10n.modeDictation,
    };
  }

  IconData get icon => switch (this) {
    ReviewMode.flashcard => Icons.style_outlined,
    ReviewMode.choice => Icons.checklist,
    ReviewMode.typing => Icons.keyboard_outlined,
    ReviewMode.dictation => Icons.hearing_outlined,
  };
}

extension ReviewRatingL10n on ReviewRating {
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      ReviewRating.again => l10n.rateAgain,
      ReviewRating.hard => l10n.rateHard,
      ReviewRating.good => l10n.rateGood,
      ReviewRating.easy => l10n.rateEasy,
    };
  }

  Color color(BuildContext context) => switch (this) {
    ReviewRating.again => context.colors.error,
    ReviewRating.hard => context.semantic.warning,
    ReviewRating.good => context.semantic.success,
    ReviewRating.easy => context.colors.primary,
  };
}

/// "10 phút", "1 ngày", "3 tháng"...
String formatInterval(BuildContext context, int minutes) {
  final l10n = context.l10n;
  if (minutes < 60) return l10n.intervalMinutes(minutes);
  if (minutes < 24 * 60) return l10n.intervalHours((minutes / 60).round());
  final days = (minutes / (24 * 60)).round();
  if (days < 30) return l10n.intervalDays(days);
  if (days < 365) {
    return l10n.intervalMonths(
      double.parse((days / 30).toStringAsFixed(1)).toString().replaceAll(RegExp(r'\.0$'), ''),
    );
  }
  return l10n.intervalYears(
    double.parse((days / 365).toStringAsFixed(1)).toString().replaceAll(RegExp(r'\.0$'), ''),
  );
}
