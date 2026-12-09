import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/practice.dart';

enum LookupStatus { initial, loading, success, failure }

final class LookupState extends Equatable {
  const LookupState({
    this.status = LookupStatus.initial,
    this.term = '',
    this.result,
    this.failure,
  });

  final LookupStatus status;
  final String term;
  final WordLookup? result;
  final Failure? failure;

  @override
  List<Object?> get props => [status, term, result, failure];
}

class LookupCubit extends Cubit<LookupState> {
  LookupCubit(this._repository) : super(const LookupState());

  final PracticeRepository _repository;

  Future<void> lookup(String term) async {
    final query = term.trim();
    if (query.isEmpty) return;
    emit(LookupState(status: LookupStatus.loading, term: query, result: state.result));
    final result = await _repository.lookup(query);
    if (isClosed) return;
    emit(
      result.fold(
        (f) => LookupState(status: LookupStatus.failure, term: query, failure: f),
        (r) => LookupState(status: LookupStatus.success, term: query, result: r),
      ),
    );
  }
}
