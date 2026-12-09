import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/network_guard.dart';
import '../../../core/utils/result.dart';
import '../../words/domain/entities/word.dart';
import '../domain/practice.dart';

class PracticeRepositoryImpl implements PracticeRepository {
  const PracticeRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Result<WordLookup>> lookup(String term) => guard(() async {
    final j = (await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.lookup,
      queryParameters: {'term': term.trim()},
    )).data!;
    return parseLookup(j);
  });

  @override
  Future<Result<String>> translate(String text, {String from = 'en', String to = 'vi'}) =>
      guard(() async {
        final j = (await _dio.post<Map<String, dynamic>>(
          ApiEndpoints.translate,
          data: {'text': text.trim(), 'from': from, 'to': to},
        )).data!;
        return j['translation'] as String;
      });

  @override
  Future<Result<List<GrammarIssue>>> checkGrammar(String text) => guard(() async {
    final j = (await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.grammar,
      data: {'text': text},
    )).data!;
    return _issues(j['issues']);
  });

  @override
  Future<Result<List<PracticeExercise>>> getExercises(PracticeType type, {int count = 10}) =>
      guard(() async {
        final list = (await _dio.get<List<dynamic>>(
          ApiEndpoints.practiceExercises,
          queryParameters: {'type': type.name, 'count': count},
        )).data!;
        return list.cast<Map<String, dynamic>>().map(parseExercise).toList();
      });

  @override
  Future<Result<PracticeFeedback>> checkSentence(String wordId, String sentence) => guard(() async {
    final j = (await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.practiceSentenceCheck,
      data: {'wordId': wordId, 'sentence': sentence.trim()},
    )).data!;
    return PracticeFeedback(
      score: j['score'] as int,
      usesWord: j['usesWord'] as bool,
      usedForm: j['usedForm'] as String?,
      grammarChecked: j['grammarChecked'] as bool,
      issues: _issues(j['issues']),
      reference: j['example'] as String?,
    );
  });

  @override
  Future<Result<PracticeFeedback>> checkTranslation(
    String wordId,
    int exampleIndex,
    String answer,
  ) => guard(() async {
    final j = (await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.practiceTranslationCheck,
      data: {'wordId': wordId, 'exampleIndex': exampleIndex, 'answer': answer.trim()},
    )).data!;
    return PracticeFeedback(
      score: j['score'] as int,
      usesWord: j['usesWord'] as bool,
      grammarChecked: j['grammarChecked'] as bool,
      issues: _issues(j['issues']),
      reference: j['reference'] as String?,
      similarity: (j['similarity'] as num?)?.toDouble(),
    );
  });

  static WordLookup parseLookup(Map<String, dynamic> j) => WordLookup(
    term: j['term'] as String,
    ipa: j['ipa'] as String?,
    audioUrl: j['audioUrl'] as String?,
    meaning: j['meaning'] as String?,
    partOfSpeech: PartOfSpeech.fromJson(j['partOfSpeech'] as String?),
    senses: (j['senses'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(
          (s) => LookupSense(
            partOfSpeech: PartOfSpeech.fromJson(s['partOfSpeech'] as String?),
            definition: s['definition'] as String,
            definitionVi: s['definitionVi'] as String?,
            example: s['example'] as String?,
          ),
        )
        .toList(),
    synonyms: (j['synonyms'] as List<dynamic>? ?? const []).cast<String>(),
    existingWordId: j['existingWordId'] as String?,
    foundInDictionary: j['foundInDictionary'] as bool? ?? false,
    translated: j['translated'] as bool? ?? false,
  );

  static PracticeExercise parseExercise(Map<String, dynamic> j) => PracticeExercise(
    wordId: j['wordId'] as String,
    type: PracticeType.values.byName(j['type'] as String),
    term: j['term'] as String,
    meaning: j['meaning'] as String,
    prompt: j['prompt'] as String,
    exampleIndex: j['exampleIndex'] as int?,
    answer: j['answer'] as String?,
  );

  static List<GrammarIssue> _issues(Object? json) => (json as List<dynamic>? ?? const [])
      .cast<Map<String, dynamic>>()
      .map(
        (i) => GrammarIssue(
          offset: i['offset'] as int,
          length: i['length'] as int,
          message: i['message'] as String,
          replacements: (i['replacements'] as List<dynamic>? ?? const []).cast<String>(),
          kind: GrammarIssueKind.fromJson(i['kind'] as String?),
        ),
      )
      .toList();
}
