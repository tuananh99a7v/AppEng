import 'package:equatable/equatable.dart';

import '../../../core/utils/result.dart';

class StatsSummary extends Equatable {
  const StatsSummary({
    required this.totalWords,
    required this.newWords,
    required this.learningWords,
    required this.reviewWords,
    required this.matureWords,
    required this.dueToday,
    required this.newAvailableToday,
    required this.reviewedToday,
    required this.studiedToday,
    required this.currentStreak,
    required this.longestStreak,
  });

  final int totalWords;
  final int newWords;
  final int learningWords;
  final int reviewWords;
  final int matureWords;
  final int dueToday;
  final int newAvailableToday;
  final int reviewedToday;
  final bool studiedToday;
  final int currentStreak;
  final int longestStreak;

  int get todayRemaining => dueToday + newAvailableToday;

  /// Đã học (không còn là từ mới).
  int get learnedWords => totalWords - newWords;

  @override
  List<Object?> get props => [
    totalWords,
    newWords,
    learningWords,
    reviewWords,
    matureWords,
    dueToday,
    newAvailableToday,
    reviewedToday,
    studiedToday,
    currentStreak,
    longestStreak,
  ];
}

class DailyStat extends Equatable {
  const DailyStat({
    required this.date,
    required this.reviews,
    required this.correct,
    required this.newCardsStudied,
    required this.wordsAdded,
  });

  final DateTime date;
  final int reviews;
  final int correct;
  final int newCardsStudied;
  final int wordsAdded;

  @override
  List<Object?> get props => [date, reviews, correct, newCardsStudied, wordsAdded];
}

abstract interface class StatsRepository {
  Future<Result<StatsSummary>> getSummary();

  /// Số liệu từng ngày học trong [days] ngày gần nhất.
  Future<Result<List<DailyStat>>> getDaily({int days = 30});
}
