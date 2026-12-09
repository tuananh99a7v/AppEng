import 'package:equatable/equatable.dart';

import '../../../words/domain/entities/word.dart';

enum ReviewMode { flashcard, choice, typing, dictation }

/// 4 mức tự chấm (SM-2 biến thể Anki).
enum ReviewRating { again, hard, good, easy }

/// Khoảng cách tới lần ôn sau (phút) nếu chọn từng mức.
class NextIntervals extends Equatable {
  const NextIntervals({
    required this.again,
    required this.hard,
    required this.good,
    required this.easy,
  });

  /// Thẻ vừa bấm "Quên" quay lại trong phiên: lịch như thẻ mới học.
  static const relearning = NextIntervals(again: 10, hard: 1440, good: 1440, easy: 5760);

  final int again;
  final int hard;
  final int good;
  final int easy;

  int of(ReviewRating rating) => switch (rating) {
    ReviewRating.again => again,
    ReviewRating.hard => hard,
    ReviewRating.good => good,
    ReviewRating.easy => easy,
  };

  @override
  List<Object?> get props => [again, hard, good, easy];
}

class ReviewCard extends Equatable {
  const ReviewCard({
    required this.cardId,
    required this.wordId,
    required this.status,
    required this.term,
    required this.partOfSpeech,
    required this.meaning,
    required this.nextIntervals,
    this.ipa,
    this.examples = const [],
    this.note,
    this.audioUrl,
    this.tags = const [],
    this.choices,
  });

  final String cardId;
  final String wordId;
  final LearningStatus status;
  final String term;
  final String? ipa;
  final PartOfSpeech partOfSpeech;
  final String meaning;
  final List<WordExample> examples;
  final String? note;
  final String? audioUrl;
  final List<String> tags;

  /// Chỉ có ở chế độ trắc nghiệm: 1 nghĩa đúng + tối đa 3 nghĩa nhiễu.
  final List<String>? choices;
  final NextIntervals nextIntervals;

  ReviewCard asRelearning() => ReviewCard(
    cardId: cardId,
    wordId: wordId,
    status: LearningStatus.learning,
    term: term,
    ipa: ipa,
    partOfSpeech: partOfSpeech,
    meaning: meaning,
    examples: examples,
    note: note,
    audioUrl: audioUrl,
    tags: tags,
    choices: choices,
    nextIntervals: NextIntervals.relearning,
  );

  @override
  List<Object?> get props => [cardId, status, nextIntervals, choices];
}

class ReviewCounts extends Equatable {
  const ReviewCounts({required this.due, required this.newCards, required this.reviewedToday});

  final int due;
  final int newCards;
  final int reviewedToday;

  int get remaining => due + newCards;

  @override
  List<Object?> get props => [due, newCards, reviewedToday];
}

class ReviewQueue extends Equatable {
  const ReviewQueue({required this.counts, required this.cards});

  final ReviewCounts counts;
  final List<ReviewCard> cards;

  @override
  List<Object?> get props => [counts, cards];
}

class ReviewSubmission extends Equatable {
  const ReviewSubmission({
    required this.clientReviewId,
    required this.cardId,
    required this.rating,
    required this.mode,
    required this.durationMs,
    this.answer,
  });

  /// Sinh một lần ở app; gửi lại (retry) cùng giá trị không bị chấm hai lần.
  final String clientReviewId;
  final String cardId;
  final ReviewRating rating;
  final ReviewMode mode;
  final int durationMs;
  final String? answer;

  @override
  List<Object?> get props => [clientReviewId, cardId, rating, mode, durationMs, answer];
}

class ReviewResult extends Equatable {
  const ReviewResult({
    required this.cardId,
    required this.status,
    required this.intervalDays,
    required this.counts,
  });

  final String cardId;
  final LearningStatus status;
  final int intervalDays;
  final ReviewCounts counts;

  @override
  List<Object?> get props => [cardId, status, intervalDays, counts];
}
