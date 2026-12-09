import 'package:app_core/core/error/failures.dart';
import 'package:app_core/core/utils/result.dart';
import 'package:app_core/features/practice/domain/practice.dart';
import 'package:app_core/features/practice/presentation/cubit/practice_session_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPracticeRepository extends Mock implements PracticeRepository {}

const cloze = PracticeExercise(
  wordId: 'w1',
  type: PracticeType.cloze,
  term: 'study',
  meaning: 'học',
  prompt: 'She _____ English every evening.',
  exampleIndex: 0,
  answer: 'studies',
);

const sentence = PracticeExercise(
  wordId: 'w2',
  type: PracticeType.sentence,
  term: 'resilient',
  meaning: 'kiên cường',
  prompt: 'resilient',
);

const translation = PracticeExercise(
  wordId: 'w3',
  type: PracticeType.translation,
  term: 'give up',
  meaning: 'từ bỏ',
  prompt: 'Anh ấy chưa bao giờ từ bỏ.',
  exampleIndex: 2,
);

PracticeFeedback feedback(int score) =>
    PracticeFeedback(score: score, usesWord: true, grammarChecked: true, issues: const []);

void main() {
  late MockPracticeRepository repo;

  setUp(() => repo = MockPracticeRepository());

  Future<PracticeSessionCubit> loaded(PracticeType type, List<PracticeExercise> list) async {
    when(
      () => repo.getExercises(type, count: any(named: 'count')),
    ).thenAnswer((_) async => Ok(list));
    final cubit = PracticeSessionCubit(repo, type: type);
    await cubit.load();
    return cubit;
  }

  test('no exercises -> empty', () async {
    final cubit = await loaded(PracticeType.cloze, []);
    expect(cubit.state.phase, PracticePhase.empty);
  });

  test('load failure -> failure phase', () async {
    when(
      () => repo.getExercises(PracticeType.sentence, count: any(named: 'count')),
    ).thenAnswer((_) async => const Err(NetworkFailure()));
    final cubit = PracticeSessionCubit(repo, type: PracticeType.sentence);
    await cubit.load();
    expect(cubit.state.phase, PracticePhase.failure);
  });

  group('cloze is graded locally', () {
    for (final (answer, score) in [
      ('studies', 100),
      ('  Studies. ', 100),
      ('studis', 70),
      ('study', 50),
      ('learns', 0),
    ]) {
      test('"$answer" -> $score', () async {
        final cubit = await loaded(PracticeType.cloze, [cloze]);
        await cubit.submit(answer);
        expect(cubit.state.phase, PracticePhase.feedback);
        expect(cubit.state.feedback!.score, score);
        expect(cubit.state.feedback!.reference, 'She studies English every evening.');
        verifyNever(() => repo.checkSentence(any(), any()));
      });
    }
  });

  test('sentence is checked by server', () async {
    when(
      () => repo.checkSentence('w2', 'She is resilient.'),
    ).thenAnswer((_) async => Ok(feedback(90)));
    final cubit = await loaded(PracticeType.sentence, [sentence]);
    await cubit.submit('She is resilient.');
    expect(cubit.state.phase, PracticePhase.feedback);
    expect(cubit.state.scores, [90]);
  });

  test('translation sends example index', () async {
    when(
      () => repo.checkTranslation('w3', 2, 'He never gave up'),
    ).thenAnswer((_) async => Ok(feedback(80)));
    final cubit = await loaded(PracticeType.translation, [translation]);
    await cubit.submit('He never gave up');
    expect(cubit.state.feedback!.score, 80);
  });

  test('check failure keeps the answer editable and reports failure', () async {
    when(
      () => repo.checkSentence(any(), any()),
    ).thenAnswer((_) async => const Err(NetworkFailure()));
    final cubit = await loaded(PracticeType.sentence, [sentence]);
    await cubit.submit('x y z');
    expect(cubit.state.phase, PracticePhase.answering);
    expect(cubit.state.failure, isA<NetworkFailure>());
    expect(cubit.state.scores, isEmpty);
  });

  test('blank answer is ignored', () async {
    final cubit = await loaded(PracticeType.cloze, [cloze]);
    await cubit.submit('   ');
    expect(cubit.state.phase, PracticePhase.answering);
  });

  test('skip scores 0, next finishes, average is computed', () async {
    final cubit = await loaded(PracticeType.cloze, [cloze, cloze, cloze]);
    await cubit.submit('studies'); // 100
    cubit.next();
    await cubit.submit('studis'); // 70
    cubit.next();
    cubit.skip(); // 0 và sang bài tiếp → hết
    expect(cubit.state.phase, PracticePhase.finished);
    expect(cubit.state.scores, [100, 70, 0]);
    expect(cubit.state.averageScore, 57);
  });
}
