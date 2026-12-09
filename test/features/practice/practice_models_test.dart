import 'package:app_core/features/practice/data/practice_repository_impl.dart';
import 'package:app_core/features/practice/domain/practice.dart';
import 'package:app_core/features/practice/presentation/widgets/grammar_widgets.dart';
import 'package:app_core/features/words/domain/entities/word.dart';
import 'package:flutter_test/flutter_test.dart';

GrammarIssue issue(int offset, int length, [GrammarIssueKind kind = GrammarIssueKind.grammar]) =>
    GrammarIssue(offset: offset, length: length, message: 'm', replacements: const [], kind: kind);

void main() {
  group('lookup parsing', () {
    final lookup = PracticeRepositoryImpl.parseLookup({
      'term': 'resilient',
      'ipa': null,
      'audioUrl': 'https://x/a.mp3',
      'meaning': 'kiên cường',
      'partOfSpeech': 'adjective',
      'senses': [
        {
          'partOfSpeech': 'adjective',
          'definition': 'Able to recover.',
          'definitionVi': 'Có thể phục hồi.',
          'example': 'Kids are resilient.',
        },
        {
          'partOfSpeech': 'adjective',
          'definition': 'Elastic.',
          'definitionVi': null,
          'example': null,
        },
      ],
      'synonyms': ['tough'],
      'existingWordId': null,
      'foundInDictionary': true,
      'translated': true,
    });

    test('maps fields', () {
      expect(lookup.partOfSpeech, PartOfSpeech.adjective);
      expect(lookup.senses, hasLength(2));
      expect(lookup.senses.first.definitionVi, 'Có thể phục hồi.');
      expect(lookup.synonyms, ['tough']);
    });

    test('toDraft carries dictionary data and examples', () {
      final draft = lookup.toDraft();
      expect(draft.term, 'resilient');
      expect(draft.meaning, 'kiên cường');
      expect(draft.audioUrl, 'https://x/a.mp3');
      expect(draft.examples.map((e) => e.text), ['Kids are resilient.']);
      expect(draft.fromDictionary, isTrue);
    });
  });

  test('exercise parsing', () {
    final e = PracticeRepositoryImpl.parseExercise({
      'wordId': 'w',
      'type': 'translation',
      'term': 't',
      'meaning': 'm',
      'prompt': 'p',
      'exampleIndex': 1,
      'answer': null,
    });
    expect(e.type, PracticeType.translation);
    expect(e.exampleIndex, 1);
  });

  test('unknown issue kind falls back to grammar', () {
    expect(GrammarIssueKind.fromJson('whatever'), GrammarIssueKind.grammar);
    expect(GrammarIssueKind.fromJson('spelling'), GrammarIssueKind.spelling);
  });

  group('GrammarIssue', () {
    test('applyTo replaces the fragment', () {
      expect(issue(4, 2).applyTo('She go home', 'goes'), 'She goes home');
      expect(issue(4, 2).fragmentOf('She go home'), 'go');
    });

    test('out-of-range offsets are ignored', () {
      expect(issue(50, 2).applyTo('short', 'x'), 'short');
      expect(issue(50, 2).fragmentOf('short'), '');
    });
  });

  group('HighlightedText.segments', () {
    test('splits text around issues in order', () {
      final segs = HighlightedText.segments('She go to school every days.', [
        issue(23, 4),
        issue(4, 2),
      ]);
      expect(segs.map((s) => s.$1).join(), 'She go to school every days.');
      expect(segs.where((s) => s.$2 != null).map((s) => s.$1), ['go', 'days']);
    });

    test('skips overlapping and invalid issues', () {
      final segs = HighlightedText.segments('abcdef', [issue(0, 3), issue(1, 2), issue(4, 10)]);
      expect(segs.map((s) => s.$1).join(), 'abcdef');
      expect(segs.where((s) => s.$2 != null).map((s) => s.$1), ['abc']);
    });
  });
}
