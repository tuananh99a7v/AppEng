import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../review/domain/services/answer_grader.dart';
import '../../domain/practice.dart';

enum PracticePhase { loading, empty, answering, checking, feedback, finished, failure }

final class PracticeSessionState extends Equatable {
  const PracticeSessionState({
    required this.type,
    this.phase = PracticePhase.loading,
    this.exercises = const [],
    this.index = 0,
    this.answer = '',
    this.feedback,
    this.scores = const [],
    this.failure,
  });

  final PracticeType type;
  final PracticePhase phase;
  final List<PracticeExercise> exercises;
  final int index;

  /// Câu trả lời vừa nộp.
  final String answer;
  final PracticeFeedback? feedback;
  final List<int> scores;

  /// Lỗi tải bài (phase failure) hoặc lỗi chấm (vẫn ở phase answering để thử lại).
  final Failure? failure;

  PracticeExercise? get current => index < exercises.length ? exercises[index] : null;

  int get averageScore =>
      scores.isEmpty ? 0 : (scores.reduce((a, b) => a + b) / scores.length).round();

  PracticeSessionState copyWith({
    PracticePhase? phase,
    List<PracticeExercise>? exercises,
    int? index,
    String? answer,
    PracticeFeedback? Function()? feedback,
    List<int>? scores,
    Failure? Function()? failure,
  }) => PracticeSessionState(
    type: type,
    phase: phase ?? this.phase,
    exercises: exercises ?? this.exercises,
    index: index ?? this.index,
    answer: answer ?? this.answer,
    feedback: feedback != null ? feedback() : this.feedback,
    scores: scores ?? this.scores,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [type, phase, exercises, index, answer, feedback, scores, failure];
}

/// Một lượt luyện tập: điền từ (chấm ngay trên máy), đặt câu / dịch (chấm ở server).
class PracticeSessionCubit extends Cubit<PracticeSessionState> {
  PracticeSessionCubit(this._repository, {required PracticeType type, this.count = 10})
    : super(PracticeSessionState(type: type));

  final PracticeRepository _repository;
  final int count;

  Future<void> load() async {
    emit(PracticeSessionState(type: state.type));
    final result = await _repository.getExercises(state.type, count: count);
    if (isClosed) return;
    emit(
      result.fold(
        (f) => PracticeSessionState(type: state.type, phase: PracticePhase.failure, failure: f),
        (list) => PracticeSessionState(
          type: state.type,
          exercises: list,
          phase: list.isEmpty ? PracticePhase.empty : PracticePhase.answering,
        ),
      ),
    );
  }

  Future<void> submit(String answer) async {
    final exercise = state.current;
    if (exercise == null || state.phase != PracticePhase.answering || answer.trim().isEmpty) return;

    if (exercise.type == PracticeType.cloze) {
      _finish(answer, gradeCloze(exercise, answer));
      return;
    }

    emit(state.copyWith(phase: PracticePhase.checking, answer: answer, failure: () => null));
    final result = exercise.type == PracticeType.sentence
        ? await _repository.checkSentence(exercise.wordId, answer)
        : await _repository.checkTranslation(exercise.wordId, exercise.exampleIndex ?? 0, answer);
    if (isClosed) return;
    result.fold(
      (f) => emit(state.copyWith(phase: PracticePhase.answering, failure: () => f)),
      (feedback) => _finish(answer, feedback),
    );
  }

  /// Bỏ qua bài hiện tại (tính 0 điểm).
  void skip() {
    if (state.phase != PracticePhase.answering) return;
    emit(state.copyWith(scores: [...state.scores, 0]));
    next();
  }

  void next() {
    final nextIndex = state.index + 1;
    emit(
      state.copyWith(
        index: nextIndex,
        phase: nextIndex >= state.exercises.length
            ? PracticePhase.finished
            : PracticePhase.answering,
        answer: '',
        feedback: () => null,
        failure: () => null,
      ),
    );
  }

  void _finish(String answer, PracticeFeedback feedback) => emit(
    state.copyWith(
      phase: PracticePhase.feedback,
      answer: answer,
      feedback: () => feedback,
      scores: [...state.scores, feedback.score],
    ),
  );

  /// Điền từ: đúng 100, sai một ký tự 70, đúng từ gốc nhưng sai dạng ("study" thay vì "studies") 50,
  /// sai 0. Câu mẫu là câu đã điền đáp án.
  static PracticeFeedback gradeCloze(PracticeExercise exercise, String answer) {
    final expected = exercise.answer ?? exercise.term;
    final match = AnswerGrader.matchTyped(expected, answer);
    final baseForm =
        match == AnswerMatch.wrong &&
        AnswerGrader.matchTyped(exercise.term, answer) == AnswerMatch.exact;
    return PracticeFeedback(
      score: switch (match) {
        AnswerMatch.exact => 100,
        AnswerMatch.typo => 70,
        AnswerMatch.wrong => baseForm ? 50 : 0,
      },
      usesWord: match != AnswerMatch.wrong || baseForm,
      usedForm: expected,
      grammarChecked: false,
      issues: const [],
      reference: exercise.prompt.replaceFirst(PracticeExercise.blank, expected),
    );
  }
}
