import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/network_guard.dart';
import '../../../core/utils/result.dart';
import '../domain/stats.dart';

class StatsRepositoryImpl implements StatsRepository {
  const StatsRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Result<StatsSummary>> getSummary() => guard(() async {
    final j = (await _dio.get<Map<String, dynamic>>(ApiEndpoints.statsSummary)).data!;
    return StatsSummary(
      totalWords: j['totalWords'] as int,
      newWords: j['newWords'] as int,
      learningWords: j['learningWords'] as int,
      reviewWords: j['reviewWords'] as int,
      matureWords: j['matureWords'] as int,
      dueToday: j['dueToday'] as int,
      newAvailableToday: j['newAvailableToday'] as int,
      reviewedToday: j['reviewedToday'] as int,
      studiedToday: j['studiedToday'] as bool,
      currentStreak: j['currentStreak'] as int,
      longestStreak: j['longestStreak'] as int,
    );
  });

  @override
  Future<Result<List<DailyStat>>> getDaily({int days = 30}) => guard(() async {
    final summaryDays = days.clamp(1, 366);
    final today = DateTime.now();
    final from = today.subtract(Duration(days: summaryDays - 1));
    final response = await _dio.get<List<dynamic>>(
      ApiEndpoints.statsDaily,
      queryParameters: {'from': _date(from)},
    );
    return response.data!
        .cast<Map<String, dynamic>>()
        .map(
          (j) => DailyStat(
            date: DateTime.parse(j['date'] as String),
            reviews: j['reviews'] as int,
            correct: j['correct'] as int,
            newCardsStudied: j['newCardsStudied'] as int,
            wordsAdded: j['wordsAdded'] as int,
          ),
        )
        .toList();
  });

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
