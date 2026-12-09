import '../../../../core/utils/result.dart';
import '../entities/review.dart';

abstract interface class ReviewRepository {
  /// Thẻ cần ôn hôm nay: đến hạn trước, rồi tới từ mới trong giới hạn mỗi ngày.
  Future<Result<ReviewQueue>> getQueue({required ReviewMode mode, int limit = 20});

  Future<Result<ReviewResult>> submit(ReviewSubmission submission);
}
