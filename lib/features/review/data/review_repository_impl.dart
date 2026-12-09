import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/network_guard.dart';
import '../../../core/utils/result.dart';
import '../../words/data/models/word_models.dart';
import '../../words/domain/entities/word.dart';
import '../domain/entities/review.dart';
import '../domain/repositories/review_repository.dart';

class ReviewRemoteDataSource {
  const ReviewRemoteDataSource(this._dio);

  final Dio _dio;

  Future<ReviewQueue> getQueue(ReviewMode mode, int limit) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.reviewQueue,
      queryParameters: {'mode': mode.name, 'limit': limit},
    );
    final json = response.data!;
    return ReviewQueue(
      counts: _counts(json['counts'] as Map<String, dynamic>),
      cards: (json['cards'] as List<dynamic>).cast<Map<String, dynamic>>().map(_card).toList(),
    );
  }

  Future<ReviewResult> submit(ReviewSubmission s) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.reviews,
      data: {
        'clientReviewId': s.clientReviewId,
        'cardId': s.cardId,
        'rating': s.rating.name,
        'mode': s.mode.name,
        'durationMs': s.durationMs,
        'answer': s.answer,
      },
    );
    final json = response.data!;
    return ReviewResult(
      cardId: json['cardId'] as String,
      status: LearningStatus.fromJson(json['status'] as String?),
      intervalDays: json['intervalDays'] as int,
      counts: _counts(json['counts'] as Map<String, dynamic>),
    );
  }

  static ReviewCounts _counts(Map<String, dynamic> json) => ReviewCounts(
    due: json['due'] as int,
    newCards: json['new'] as int,
    reviewedToday: json['reviewedToday'] as int,
  );

  static ReviewCard _card(Map<String, dynamic> json) {
    final next = json['nextIntervals'] as Map<String, dynamic>;
    return ReviewCard(
      cardId: json['cardId'] as String,
      wordId: json['wordId'] as String,
      status: LearningStatus.fromJson(json['status'] as String?),
      term: json['term'] as String,
      ipa: json['ipa'] as String?,
      partOfSpeech: PartOfSpeech.fromJson(json['partOfSpeech'] as String?),
      meaning: json['meaning'] as String,
      examples: (json['examples'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(WordJson.example)
          .toList(),
      note: json['note'] as String?,
      audioUrl: json['audioUrl'] as String?,
      tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
      choices: (json['choices'] as List<dynamic>?)?.cast<String>(),
      nextIntervals: NextIntervals(
        again: next['again'] as int,
        hard: next['hard'] as int,
        good: next['good'] as int,
        easy: next['easy'] as int,
      ),
    );
  }
}

class ReviewRepositoryImpl implements ReviewRepository {
  const ReviewRepositoryImpl(this._remote);

  final ReviewRemoteDataSource _remote;

  @override
  Future<Result<ReviewQueue>> getQueue({required ReviewMode mode, int limit = 20}) =>
      guard(() => _remote.getQueue(mode, limit));

  @override
  Future<Result<ReviewResult>> submit(ReviewSubmission submission) =>
      guard(() => _remote.submit(submission));
}
