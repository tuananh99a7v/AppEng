import 'dart:async';

import 'package:app_core/core/utils/result.dart';
import 'package:app_core/features/practice/domain/practice.dart';
import 'package:app_core/features/practice/presentation/cubit/lookup_cubit.dart';
import 'package:app_core/features/words/domain/entities/word.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPracticeRepository extends Mock implements PracticeRepository {}

WordLookup lookupOf(String term) => WordLookup(
  term: term,
  partOfSpeech: PartOfSpeech.adjective,
  senses: const [],
  synonyms: const [],
  foundInDictionary: true,
  translated: true,
);

void main() {
  test('a slow earlier lookup does not overwrite a later one', () async {
    final repo = MockPracticeRepository();
    final slow = Completer<Result<WordLookup>>();
    when(() => repo.lookup('happy')).thenAnswer((_) => slow.future);
    when(() => repo.lookup('joyful')).thenAnswer((_) async => Ok(lookupOf('joyful')));
    final cubit = LookupCubit(repo);

    final first = cubit.lookup('happy');
    await cubit.lookup('joyful');
    slow.complete(Ok(lookupOf('happy')));
    await first;

    expect(cubit.state.status, LookupStatus.success);
    expect(cubit.state.result!.term, 'joyful');
  });
}
