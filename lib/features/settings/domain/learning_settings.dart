import 'package:equatable/equatable.dart';

import '../../../core/utils/result.dart';

/// Cấu hình học lưu trên server (áp dụng cho mọi thiết bị của user).
class LearningSettings extends Equatable {
  const LearningSettings({
    required this.timeZone,
    required this.dayStartHour,
    required this.newCardsPerDay,
    required this.maxReviewsPerDay,
  });

  final String timeZone;
  final int dayStartHour;
  final int newCardsPerDay;
  final int maxReviewsPerDay;

  LearningSettings copyWith({int? dayStartHour, int? newCardsPerDay, int? maxReviewsPerDay}) =>
      LearningSettings(
        timeZone: timeZone,
        dayStartHour: dayStartHour ?? this.dayStartHour,
        newCardsPerDay: newCardsPerDay ?? this.newCardsPerDay,
        maxReviewsPerDay: maxReviewsPerDay ?? this.maxReviewsPerDay,
      );

  @override
  List<Object?> get props => [timeZone, dayStartHour, newCardsPerDay, maxReviewsPerDay];
}

abstract interface class LearningSettingsRepository {
  Future<Result<LearningSettings>> get();

  Future<Result<LearningSettings>> update(LearningSettings settings);
}
