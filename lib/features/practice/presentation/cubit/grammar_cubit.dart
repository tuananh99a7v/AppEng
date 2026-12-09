import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/practice.dart';

enum GrammarStatus { initial, checking, done, failure }

final class GrammarState extends Equatable {
  const GrammarState({
    this.status = GrammarStatus.initial,
    this.text = '',
    this.issues = const [],
    this.failure,
  });

  final GrammarStatus status;

  /// Văn bản đã được kiểm tra (vị trí lỗi tính trên văn bản này).
  final String text;
  final List<GrammarIssue> issues;
  final Failure? failure;

  @override
  List<Object?> get props => [status, text, issues, failure];
}

class GrammarCubit extends Cubit<GrammarState> {
  GrammarCubit(this._repository) : super(const GrammarState());

  final PracticeRepository _repository;

  Future<void> check(String text) async {
    if (text.trim().isEmpty) return;
    emit(GrammarState(status: GrammarStatus.checking, text: text, issues: state.issues));
    final result = await _repository.checkGrammar(text);
    if (isClosed) return;
    emit(
      result.fold(
        (f) => GrammarState(status: GrammarStatus.failure, text: text, failure: f),
        (issues) => GrammarState(status: GrammarStatus.done, text: text, issues: issues),
      ),
    );
  }

  /// Áp dụng gợi ý sửa rồi kiểm tra lại (vị trí các lỗi khác thay đổi sau khi sửa). Trả về văn bản mới.
  Future<String> apply(GrammarIssue issue, String replacement) async {
    final text = issue.applyTo(state.text, replacement);
    await check(text);
    return text;
  }
}
