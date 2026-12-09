import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/word.dart';
import '../../domain/repositories/words_repository.dart';

enum WordFormStatus { loading, ready, saving, saved, deleted, failure }

final class WordFormState extends Equatable {
  const WordFormState({
    this.status = WordFormStatus.loading,
    this.word,
    this.tagSuggestions = const [],
    this.failure,
  });

  final WordFormStatus status;

  /// Từ đang sửa (null khi thêm mới).
  final Word? word;
  final List<String> tagSuggestions;
  final Failure? failure;

  WordFormState copyWith({
    WordFormStatus? status,
    Word? word,
    List<String>? tagSuggestions,
    Failure? Function()? failure,
  }) {
    return WordFormState(
      status: status ?? this.status,
      word: word ?? this.word,
      tagSuggestions: tagSuggestions ?? this.tagSuggestions,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [status, word, tagSuggestions, failure];
}

class WordFormCubit extends Cubit<WordFormState> {
  WordFormCubit(this._repository) : super(const WordFormState());

  final WordsRepository _repository;

  Future<void> load(String? wordId) async {
    final tags = await _repository.getTags();
    final suggestions = tags.dataOrNull?.map((t) => t.name).toList() ?? const <String>[];

    if (wordId == null) {
      emit(state.copyWith(status: WordFormStatus.ready, tagSuggestions: suggestions));
      return;
    }

    final result = await _repository.getWord(wordId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(status: WordFormStatus.failure, failure: () => failure)),
      (word) => emit(
        state.copyWith(status: WordFormStatus.ready, word: word, tagSuggestions: suggestions),
      ),
    );
  }

  Future<void> save(WordInput input) async {
    if (state.status == WordFormStatus.saving) return;
    emit(state.copyWith(status: WordFormStatus.saving, failure: () => null));

    final word = state.word;
    final result = word == null
        ? await _repository.createWord(input)
        : await _repository.updateWord(word.id, input);
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(status: WordFormStatus.ready, failure: () => failure)),
      (_) => emit(state.copyWith(status: WordFormStatus.saved)),
    );
  }

  Future<void> delete() async {
    final word = state.word;
    if (word == null) return;
    emit(state.copyWith(status: WordFormStatus.saving, failure: () => null));

    final result = await _repository.deleteWord(word.id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(status: WordFormStatus.ready, failure: () => failure)),
      (_) => emit(state.copyWith(status: WordFormStatus.deleted)),
    );
  }

  Future<void> resetProgress() async {
    final word = state.word;
    if (word == null) return;

    final result = await _repository.resetProgress(word.id);
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(state.copyWith(failure: () => failure)),
      (_) => load(word.id),
    );
  }
}
