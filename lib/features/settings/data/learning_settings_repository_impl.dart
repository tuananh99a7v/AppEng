import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/network_guard.dart';
import '../../../core/utils/result.dart';
import '../domain/learning_settings.dart';

class LearningSettingsRepositoryImpl implements LearningSettingsRepository {
  const LearningSettingsRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Result<LearningSettings>> get() => guard(
    () async => _fromJson((await _dio.get<Map<String, dynamic>>(ApiEndpoints.settings)).data!),
  );

  @override
  Future<Result<LearningSettings>> update(LearningSettings s) => guard(() async {
    final response = await _dio.put<Map<String, dynamic>>(
      ApiEndpoints.settings,
      data: {
        'timeZone': s.timeZone,
        'dayStartHour': s.dayStartHour,
        'newCardsPerDay': s.newCardsPerDay,
        'maxReviewsPerDay': s.maxReviewsPerDay,
      },
    );
    return _fromJson(response.data!);
  });

  static LearningSettings _fromJson(Map<String, dynamic> j) => LearningSettings(
    timeZone: j['timeZone'] as String,
    dayStartHour: j['dayStartHour'] as int,
    newCardsPerDay: j['newCardsPerDay'] as int,
    maxReviewsPerDay: j['maxReviewsPerDay'] as int,
  );
}
