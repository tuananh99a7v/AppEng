import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/stats.dart';

enum StatsStatus { loading, success, failure }

final class StatsState extends Equatable {
  const StatsState({
    this.status = StatsStatus.loading,
    this.summary,
    this.daily = const [],
    this.failure,
  });

  final StatsStatus status;
  final StatsSummary? summary;
  final List<DailyStat> daily;
  final Failure? failure;

  @override
  List<Object?> get props => [status, summary, daily, failure];
}

/// Dùng cho cả Trang chủ (chỉ cần summary) và màn Thống kê (thêm số liệu theo ngày).
class StatsCubit extends Cubit<StatsState> {
  StatsCubit(this._repository) : super(const StatsState());

  final StatsRepository _repository;

  Future<void> load({bool includeDaily = false}) async {
    if (state.summary == null) emit(const StatsState());

    final results = await Future.wait([
      _repository.getSummary(),
      if (includeDaily) _repository.getDaily(),
    ]);
    if (isClosed) return;

    final summary = results[0].dataOrNull as StatsSummary?;
    final daily = includeDaily ? results[1].dataOrNull as List<DailyStat>? : const <DailyStat>[];
    final failure = results
        .map((r) => r.fold<Failure?>((f) => f, (_) => null))
        .whereType<Failure>()
        .firstOrNull;

    if (summary == null || daily == null) {
      emit(StatsState(status: StatsStatus.failure, summary: state.summary, failure: failure));
    } else {
      emit(StatsState(status: StatsStatus.success, summary: summary, daily: daily));
    }
  }
}
