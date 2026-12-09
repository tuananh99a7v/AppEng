import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/word.dart';
import '../../domain/repositories/words_repository.dart';

enum WordsListStatus { initial, loading, success, failure }

final class WordsListState extends Equatable {
  const WordsListState({
    this.status = WordsListStatus.initial,
    this.items = const [],
    this.query = const WordQuery(),
    this.totalCount = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.tags = const [],
    this.failure,
  });

  final WordsListStatus status;
  final List<WordSummary> items;
  final WordQuery query;
  final int totalCount;
  final bool hasMore;
  final bool isLoadingMore;
  final List<Tag> tags;
  final Failure? failure;

  bool get isFiltered =>
      (query.search?.isNotEmpty ?? false) || query.tag != null || query.status != null;

  WordsListState copyWith({
    WordsListStatus? status,
    List<WordSummary>? items,
    WordQuery? query,
    int? totalCount,
    bool? hasMore,
    bool? isLoadingMore,
    List<Tag>? tags,
    Failure? Function()? failure,
  }) {
    return WordsListState(
      status: status ?? this.status,
      items: items ?? this.items,
      query: query ?? this.query,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      tags: tags ?? this.tags,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    query,
    totalCount,
    hasMore,
    isLoadingMore,
    tags,
    failure,
  ];
}

/// Danh sách từ: tìm kiếm, lọc, cuộn để tải thêm trang.
class WordsListCubit extends Cubit<WordsListState> {
  WordsListCubit(this._repository) : super(const WordsListState());

  final WordsRepository _repository;
  int _requestId = 0;

  Future<void> load() => _loadFirstPage(state.query);

  Future<void> loadTags() async {
    final result = await _repository.getTags();
    if (!isClosed) result.fold((_) {}, (tags) => emit(state.copyWith(tags: tags)));
  }

  Future<void> search(String text) =>
      _loadFirstPage(state.query.copyWith(search: () => text.trim().isEmpty ? null : text.trim()));

  Future<void> filterStatus(LearningStatus? status) =>
      _loadFirstPage(state.query.copyWith(status: () => status));

  Future<void> filterTag(String? tag) => _loadFirstPage(state.query.copyWith(tag: () => tag));

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore || state.status != WordsListStatus.success) return;

    final requestId = _requestId;
    emit(state.copyWith(isLoadingMore: true));
    final result = await _repository.getWords(state.query.copyWith(page: state.query.page + 1));
    if (isClosed || requestId != _requestId) return;

    result.fold(
      (failure) => emit(state.copyWith(isLoadingMore: false, failure: () => failure)),
      (page) => emit(
        state.copyWith(
          items: [...state.items, ...page.items],
          query: state.query.copyWith(page: page.page),
          totalCount: page.totalCount,
          hasMore: page.hasNextPage,
          isLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> _loadFirstPage(WordQuery query) async {
    final requestId = ++_requestId; // bỏ qua kết quả của request cũ (gõ tìm kiếm nhanh)
    final firstPage = query.copyWith(page: 1);
    emit(
      state.copyWith(
        status: WordsListStatus.loading,
        query: firstPage,
        isLoadingMore: false,
        failure: () => null,
      ),
    );

    final result = await _repository.getWords(firstPage);
    if (isClosed || requestId != _requestId) return;

    result.fold(
      (failure) => emit(state.copyWith(status: WordsListStatus.failure, failure: () => failure)),
      (page) => emit(
        state.copyWith(
          status: WordsListStatus.success,
          items: page.items,
          totalCount: page.totalCount,
          hasMore: page.hasNextPage,
        ),
      ),
    );
  }
}
