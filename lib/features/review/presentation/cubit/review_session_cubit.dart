import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/review.dart';
import '../../domain/repositories/review_repository.dart';
import '../../domain/services/answer_grader.dart';

enum SessionStatus { loading, inProgress, finished, empty, failure }

/// Thẻ hiện tại đang ở bước hỏi hay đã trả lời (hiện đáp án).
enum CardPhase { question, answered }

final class ReviewSessionState extends Equatable {
  const ReviewSessionState({
    required this.mode,
    this.status = SessionStatus.loading,
    this.queue = const [],
    this.phase = CardPhase.question,
    this.suggestedRating,
    this.typedMatch,
    this.selectedChoice,
    this.reviewed = 0,
    this.correct = 0,
    this.lapses = 0,
    this.unsaved = 0,
    this.failure,
  });

  final ReviewMode mode;
  final SessionStatus status;
  final List<ReviewCard> queue;
  final CardPhase phase;

  /// Mức chấm tự động (trắc nghiệm / gõ từ); flashcard thì người học tự chọn.
  final ReviewRating? suggestedRating;
  final AnswerMatch? typedMatch;
  final String? selectedChoice;

  final int reviewed;
  final int correct;
  final int lapses;

  /// Số kết quả chưa lưu được lên server (mất mạng).
  final int unsaved;
  final Failure? failure;

  ReviewCard? get current => queue.isEmpty ? null : queue.first;

  /// Trắc nghiệm cần ít nhất 2 phương án; thiếu thì thẻ đó hiển thị như flashcard.
  ReviewMode get currentMode {
    if (mode == ReviewMode.choice && (current?.choices?.length ?? 0) < 2) {
      return ReviewMode.flashcard;
    }
    return mode;
  }

  ReviewSessionState copyWith({
    SessionStatus? status,
    List<ReviewCard>? queue,
    CardPhase? phase,
    ReviewRating? Function()? suggestedRating,
    AnswerMatch? Function()? typedMatch,
    String? Function()? selectedChoice,
    int? reviewed,
    int? correct,
    int? lapses,
    int? unsaved,
    Failure? Function()? failure,
  }) {
    return ReviewSessionState(
      mode: mode,
      status: status ?? this.status,
      queue: queue ?? this.queue,
      phase: phase ?? this.phase,
      suggestedRating: suggestedRating != null ? suggestedRating() : this.suggestedRating,
      typedMatch: typedMatch != null ? typedMatch() : this.typedMatch,
      selectedChoice: selectedChoice != null ? selectedChoice() : this.selectedChoice,
      reviewed: reviewed ?? this.reviewed,
      correct: correct ?? this.correct,
      lapses: lapses ?? this.lapses,
      unsaved: unsaved ?? this.unsaved,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [
    mode,
    status,
    queue,
    phase,
    suggestedRating,
    typedMatch,
    selectedChoice,
    reviewed,
    correct,
    lapses,
    unsaved,
    failure,
  ];
}

/// Một phiên ôn: lấy hàng đợi, chấm từng thẻ, gửi kết quả nền (có retry, chống ghi trùng bằng clientReviewId).
class ReviewSessionCubit extends Cubit<ReviewSessionState> {
  ReviewSessionCubit(this._repository, {required ReviewMode mode, Uuid uuid = const Uuid()})
    : _uuid = uuid,
      super(ReviewSessionState(mode: mode));

  static const _batchSize = 20;

  /// Thẻ bấm "Quên" được hỏi lại sau vài thẻ khác.
  static const _relearnGap = 3;
  static const _retryDelays = [Duration(seconds: 1), Duration(seconds: 3)];

  final ReviewRepository _repository;
  final Uuid _uuid;
  final _watch = Stopwatch();
  final _inFlight = <Future<void>>{};
  final _unsaved = <ReviewSubmission>[];

  Future<void> start() async {
    emit(state.copyWith(status: SessionStatus.loading, failure: () => null));
    final result = await _repository.getQueue(mode: state.mode, limit: _batchSize);
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(status: SessionStatus.failure, failure: () => failure)),
      (queue) {
        if (queue.cards.isEmpty) {
          emit(
            state.copyWith(
              status: state.reviewed == 0 ? SessionStatus.empty : SessionStatus.finished,
              queue: const [],
            ),
          );
        } else {
          _showNext(queue.cards);
        }
      },
    );
  }

  /// Flashcard: lật thẻ.
  void reveal() {
    if (state.phase == CardPhase.question) emit(state.copyWith(phase: CardPhase.answered));
  }

  /// Trắc nghiệm: chọn một phương án.
  void choose(String option) {
    final card = state.current;
    if (card == null || state.phase != CardPhase.question) return;
    final rating = AnswerGrader.rateChoice(
      correct: option == card.meaning,
      elapsed: _watch.elapsed,
    );
    emit(
      state.copyWith(
        phase: CardPhase.answered,
        selectedChoice: () => option,
        suggestedRating: () => rating,
      ),
    );
  }

  /// Gõ từ / nghe rồi viết: kiểm tra câu trả lời.
  void checkTyped(String answer) {
    final card = state.current;
    if (card == null || state.phase != CardPhase.question) return;
    final match = AnswerGrader.matchTyped(card.term, answer);
    _lastAnswer = answer.trim();
    emit(
      state.copyWith(
        phase: CardPhase.answered,
        typedMatch: () => match,
        suggestedRating: () => AnswerGrader.rateTyped(match),
      ),
    );
  }

  String? _lastAnswer;

  /// Chốt mức nhớ cho thẻ hiện tại và chuyển sang thẻ kế tiếp.
  Future<void> rate(ReviewRating rating) async {
    final card = state.current;
    if (card == null || state.phase != CardPhase.answered) return;

    _send(
      ReviewSubmission(
        clientReviewId: _uuid.v4(),
        cardId: card.cardId,
        rating: rating,
        mode: state.currentMode,
        durationMs: _watch.elapsedMilliseconds.clamp(0, 3600000),
        answer: state.currentMode == ReviewMode.typing || state.currentMode == ReviewMode.dictation
            ? _lastAnswer
            : null,
      ),
    );

    final rest = state.queue.sublist(1);
    if (rating == ReviewRating.again) {
      rest.insert(rest.length < _relearnGap ? rest.length : _relearnGap, card.asRelearning());
    }

    final counted = state.copyWith(
      reviewed: state.reviewed + 1,
      correct: state.correct + (rating == ReviewRating.again ? 0 : 1),
      lapses: state.lapses + (rating == ReviewRating.again ? 1 : 0),
    );

    if (rest.isNotEmpty) {
      emit(counted);
      _showNext(rest);
      return;
    }

    // Hết thẻ trong máy: đợi các kết quả đang gửi để server tính đúng, rồi hỏi tiếp.
    emit(counted.copyWith(status: SessionStatus.loading));
    await Future.wait(_inFlight.toList());
    if (isClosed) return;

    final result = await _repository.getQueue(mode: state.mode, limit: _batchSize);
    if (isClosed) return;
    final more = result.dataOrNull?.cards ?? const <ReviewCard>[];
    if (more.isEmpty) {
      emit(state.copyWith(status: SessionStatus.finished, queue: const []));
    } else {
      _showNext(more);
    }
  }

  /// Gửi lại các kết quả chưa lưu được.
  Future<void> retryUnsaved() async {
    final pending = List<ReviewSubmission>.of(_unsaved);
    _unsaved.clear();
    emit(state.copyWith(unsaved: 0));
    pending.forEach(_send);
    await Future.wait(_inFlight.toList());
  }

  void _showNext(List<ReviewCard> queue) {
    _watch
      ..reset()
      ..start();
    _lastAnswer = null;
    emit(
      state.copyWith(
        status: SessionStatus.inProgress,
        queue: queue,
        phase: CardPhase.question,
        suggestedRating: () => null,
        typedMatch: () => null,
        selectedChoice: () => null,
      ),
    );
  }

  void _send(ReviewSubmission submission) {
    late final Future<void> task;
    task = _submitWithRetry(submission).whenComplete(() => _inFlight.remove(task));
    _inFlight.add(task);
  }

  Future<void> _submitWithRetry(ReviewSubmission submission) async {
    for (var attempt = 0; ; attempt++) {
      final result = await _repository.submit(submission);
      final failure = switch (result) {
        Ok() => null,
        Err(:final failure) => failure,
      };
      if (failure == null) return;

      // Lỗi 4xx (thẻ đã bị xoá...) thì bỏ qua; lỗi mạng / server thì thử lại.
      final retryable =
          failure is NetworkFailure ||
          (failure is ServerFailure && (failure.statusCode ?? 500) >= 500) ||
          failure is UnknownFailure;
      if (!retryable) return;

      if (attempt >= _retryDelays.length) {
        _unsaved.add(submission);
        if (!isClosed) emit(state.copyWith(unsaved: _unsaved.length));
        return;
      }
      await Future<void>.delayed(_retryDelays[attempt]);
    }
  }
}
