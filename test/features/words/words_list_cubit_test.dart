import 'dart:async';

import 'package:app_core/core/utils/paged_list.dart';
import 'package:app_core/core/utils/result.dart';
import 'package:app_core/features/words/domain/entities/word.dart';
import 'package:app_core/features/words/domain/repositories/words_repository.dart';
import 'package:app_core/features/words/presentation/cubit/words_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWordsRepository extends Mock implements WordsRepository {}

WordSummary word(String id) => WordSummary(
  id: id,
  term: id,
  partOfSpeech: PartOfSpeech.noun,
  meaning: 'nghĩa $id',
  status: LearningStatus.newWord,
  created: DateTime(2026, 12, 10),
);

PagedList<WordSummary> page(List<String> ids, {int page = 1, int total = 0}) => PagedList(
  items: ids.map(word).toList(),
  page: page,
  pageSize: 2,
  totalCount: total == 0 ? ids.length : total,
);

void main() {
  late MockWordsRepository repo;

  setUpAll(() => registerFallbackValue(const WordQuery()));
  setUp(() => repo = MockWordsRepository());

  test('loads pages and appends on loadMore', () async {
    when(() => repo.getWords(any())).thenAnswer((i) async {
      final q = i.positionalArguments.first as WordQuery;
      return Ok(q.page == 1 ? page(['a', 'b'], total: 3) : page(['c'], page: 2, total: 3));
    });
    final cubit = WordsListCubit(repo);

    await cubit.load();
    expect(cubit.state.hasMore, isTrue);
    await cubit.loadMore();

    expect(cubit.state.items.map((w) => w.id), ['a', 'b', 'c']);
    expect(cubit.state.hasMore, isFalse);
  });

  test('ignores a slow response from an older search', () async {
    final slow = Completer<Result<PagedList<WordSummary>>>();
    when(() => repo.getWords(any())).thenAnswer((i) {
      final q = i.positionalArguments.first as WordQuery;
      return q.search == 'ap' ? slow.future : Future.value(Ok(page(['apple'])));
    });
    final cubit = WordsListCubit(repo);

    final first = cubit.search('ap');
    await cubit.search('apple');
    slow.complete(Ok(page(['april'])));
    await first;

    expect(cubit.state.items.map((w) => w.id), ['apple']);
    expect(cubit.state.query.search, 'apple');
  });

  test('status filter is sent with the query', () async {
    when(() => repo.getWords(any())).thenAnswer((_) async => Ok(page([])));
    final cubit = WordsListCubit(repo);

    await cubit.filterStatus(LearningStatus.mature);

    final query = verify(() => repo.getWords(captureAny())).captured.last as WordQuery;
    expect(query.status, LearningStatus.mature);
    expect(cubit.state.isFiltered, isTrue);
  });
}
