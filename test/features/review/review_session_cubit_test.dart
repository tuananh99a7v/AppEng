import 'package:app_core/core/error/failures.dart';
import 'package:app_core/core/utils/result.dart';
import 'package:app_core/features/review/domain/entities/review.dart';
import 'package:app_core/features/review/domain/repositories/review_repository.dart';
import 'package:app_core/features/review/presentation/cubit/review_session_cubit.dart';
import 'package:app_core/features/words/domain/entities/word.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockReviewRepository extends Mock implements ReviewRepository {}

ReviewCard card(
  String id, {
  String term = 'word',
  String meaning = 'nghĩa',
  List<String>? choices,
}) => ReviewCard(
  cardId: id,
  wordId: 'w-$id',
  status: LearningStatus.review,
  term: term,
  partOfSpeech: PartOfSpeech.noun,
  meaning: meaning,
  choices: choices,
  nextIntervals: const NextIntervals(again: 10, hard: 4320, good: 8640, easy: 12960),
);

const counts = ReviewCounts(due: 2, newCards: 0, reviewedToday: 0);

ReviewResult ok(String id) =>
    ReviewResult(cardId: id, status: LearningStatus.review, intervalDays: 6, counts: counts);

void main() {
  late MockReviewRepository repo;

  setUpAll(() {
    registerFallbackValue(ReviewMode.flashcard);
    registerFallbackValue(
      const ReviewSubmission(
        clientReviewId: 'x',
        cardId: 'x',
        rating: ReviewRating.good,
        mode: ReviewMode.flashcard,
        durationMs: 0,
      ),
    );
  });

  setUp(() => repo = MockReviewRepository());

  void stubQueue(List<List<ReviewCard>> batches) {
    var call = 0;
    when(
      () => repo.getQueue(
        mode: any(named: 'mode'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async {
      final cards = call < batches.length ? batches[call] : <ReviewCard>[];
      call++;
      return Ok(ReviewQueue(counts: counts, cards: cards));
    });
  }

  List<ReviewSubmission> submitted() =>
      verify(() => repo.submit(captureAny())).captured.cast<ReviewSubmission>();

  test('empty queue on start means nothing to review today', () async {
    stubQueue([[]]);
    final cubit = ReviewSessionCubit(repo, mode: ReviewMode.flashcard);

    await cubit.start();

    expect(cubit.state.status, SessionStatus.empty);
  });

  test('flashcard: reveal, rate, move on, finish when server has no more cards', () async {
    stubQueue([
      [card('a'), card('b')],
    ]);
    when(
      () => repo.submit(any()),
    ).thenAnswer((i) async => Ok(ok((i.positionalArguments.first as ReviewSubmission).cardId)));
    final cubit = ReviewSessionCubit(repo, mode: ReviewMode.flashcard);

    await cubit.start();
    cubit.reveal();
    await cubit.rate(ReviewRating.good);
    expect(cubit.state.current!.cardId, 'b');
    expect(cubit.state.phase, CardPhase.question);

    cubit.reveal();
    await cubit.rate(ReviewRating.easy);

    expect(cubit.state.status, SessionStatus.finished);
    expect(cubit.state.reviewed, 2);
    final sent = submitted();
    expect(sent.map((s) => s.cardId), ['a', 'b']);
    expect(
      sent.map((s) => s.clientReviewId).toSet().length,
      2,
      reason: 'mỗi lượt ôn có clientReviewId riêng',
    );
  });

  test('Again puts the card back later in the session with relearning intervals', () async {
    stubQueue([
      [card('a'), card('b')],
    ]);
    when(() => repo.submit(any())).thenAnswer((i) async => Ok(ok('x')));
    final cubit = ReviewSessionCubit(repo, mode: ReviewMode.flashcard);

    await cubit.start();
    cubit.reveal();
    await cubit.rate(ReviewRating.again);

    expect(cubit.state.queue.map((c) => c.cardId), ['b', 'a']);
    expect(cubit.state.queue.last.nextIntervals, NextIntervals.relearning);
    expect(cubit.state.lapses, 1);
  });

  test('choice mode grades automatically', () async {
    stubQueue([
      [
        card('a', meaning: 'quả táo', choices: ['quả táo', 'chạy', 'đẹp', 'nhanh']),
      ],
    ]);
    final cubit = ReviewSessionCubit(repo, mode: ReviewMode.choice);

    await cubit.start();
    cubit.choose('chạy');

    expect(cubit.state.phase, CardPhase.answered);
    expect(cubit.state.suggestedRating, ReviewRating.again);
  });

  test('choice mode falls back to flashcard when there are not enough options', () async {
    stubQueue([
      [
        card('a', choices: ['nghĩa']),
      ],
    ]);
    final cubit = ReviewSessionCubit(repo, mode: ReviewMode.choice);

    await cubit.start();

    expect(cubit.state.currentMode, ReviewMode.flashcard);
  });

  test('typing mode grades the typed answer and sends it', () async {
    stubQueue([
      [card('a', term: 'resilient')],
    ]);
    when(() => repo.submit(any())).thenAnswer((_) async => Ok(ok('a')));
    final cubit = ReviewSessionCubit(repo, mode: ReviewMode.typing);

    await cubit.start();
    cubit.checkTyped('resilent');
    expect(cubit.state.suggestedRating, ReviewRating.hard);
    await cubit.rate(cubit.state.suggestedRating!);

    final sent = submitted().single;
    expect(sent.answer, 'resilent');
    expect(sent.mode, ReviewMode.typing);
  });

  test(
    'network failures are retried with the same clientReviewId, then reported as unsaved',
    () async {
      stubQueue([
        [card('a'), card('b')],
      ]);
      when(() => repo.submit(any())).thenAnswer((_) async => const Err(NetworkFailure()));
      final cubit = ReviewSessionCubit(repo, mode: ReviewMode.flashcard);

      await cubit.start();
      cubit.reveal();
      await cubit.rate(ReviewRating.good);
      await Future<void>.delayed(const Duration(seconds: 5)); // 2 lần retry: 1s + 3s

      expect(cubit.state.unsaved, 1);
      final sent = submitted();
      expect(sent.length, 3);
      expect(
        sent.map((s) => s.clientReviewId).toSet().length,
        1,
        reason: 'retry phải dùng lại clientReviewId',
      );
    },
  );
}
