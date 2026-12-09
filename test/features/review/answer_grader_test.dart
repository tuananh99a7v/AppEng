import 'package:app_core/features/review/domain/entities/review.dart';
import 'package:app_core/features/review/domain/services/answer_grader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AnswerGrader.matchTyped', () {
    test('exact match ignores case, spaces and trailing punctuation', () {
      expect(AnswerGrader.matchTyped('Look up', '  look   UP. '), AnswerMatch.exact);
      expect(AnswerGrader.matchTyped("don't", 'don’t'), AnswerMatch.exact);
    });

    test('one typo on a longer word is "almost"', () {
      expect(AnswerGrader.matchTyped('resilient', 'resilent'), AnswerMatch.typo);
      expect(AnswerGrader.matchTyped('resilient', 'resiliant'), AnswerMatch.typo);
    });

    test(
      'short words must be exact',
      () => expect(AnswerGrader.matchTyped('run', 'ran'), AnswerMatch.wrong),
    );

    test('empty or far answers are wrong', () {
      expect(AnswerGrader.matchTyped('apple', ''), AnswerMatch.wrong);
      expect(AnswerGrader.matchTyped('apple', 'banana'), AnswerMatch.wrong);
    });

    test('maps to ratings', () {
      expect(AnswerGrader.rateTyped(AnswerMatch.exact), ReviewRating.good);
      expect(AnswerGrader.rateTyped(AnswerMatch.typo), ReviewRating.hard);
      expect(AnswerGrader.rateTyped(AnswerMatch.wrong), ReviewRating.again);
    });
  });

  group('AnswerGrader.rateChoice', () {
    test(
      'wrong is Again',
      () => expect(
        AnswerGrader.rateChoice(correct: false, elapsed: Duration.zero),
        ReviewRating.again,
      ),
    );
    test(
      'quick and correct is Good',
      () => expect(
        AnswerGrader.rateChoice(correct: true, elapsed: const Duration(seconds: 3)),
        ReviewRating.good,
      ),
    );
    test(
      'slow but correct is Hard',
      () => expect(
        AnswerGrader.rateChoice(correct: true, elapsed: const Duration(seconds: 12)),
        ReviewRating.hard,
      ),
    );
  });
}
