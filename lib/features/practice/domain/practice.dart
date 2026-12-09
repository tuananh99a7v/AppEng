import 'package:equatable/equatable.dart';

import '../../../core/utils/result.dart';
import '../../words/domain/entities/word.dart';

class LookupSense extends Equatable {
  const LookupSense({
    required this.partOfSpeech,
    required this.definition,
    this.definitionVi,
    this.example,
  });

  final PartOfSpeech partOfSpeech;
  final String definition;
  final String? definitionVi;
  final String? example;

  @override
  List<Object?> get props => [partOfSpeech, definition, definitionVi, example];
}

/// Kết quả tra từ: dữ liệu từ điển Anh–Anh + nghĩa tiếng Việt gợi ý (dịch máy).
class WordLookup extends Equatable {
  const WordLookup({
    required this.term,
    required this.partOfSpeech,
    required this.senses,
    required this.synonyms,
    required this.foundInDictionary,
    required this.translated,
    this.ipa,
    this.audioUrl,
    this.meaning,
    this.existingWordId,
  });

  final String term;
  final String? ipa;
  final String? audioUrl;
  final String? meaning;
  final PartOfSpeech partOfSpeech;
  final List<LookupSense> senses;
  final List<String> synonyms;

  /// Có giá trị nếu từ đã nằm trong kho của người dùng.
  final String? existingWordId;
  final bool foundInDictionary;
  final bool translated;

  /// Ví dụ có trong từ điển (tối đa [max] câu).
  List<String> examples({int max = 3}) =>
      senses.map((s) => s.example).whereType<String>().take(max).toList();

  /// Bản nháp để mở form thêm từ.
  WordDraft toDraft() => WordDraft(
    term: term,
    meaning: meaning ?? '',
    partOfSpeech: partOfSpeech,
    ipa: ipa,
    audioUrl: audioUrl,
    examples: examples().map((e) => WordExample(text: e)).toList(),
    fromDictionary: foundInDictionary,
  );

  @override
  List<Object?> get props => [
    term,
    ipa,
    audioUrl,
    meaning,
    partOfSpeech,
    senses,
    synonyms,
    existingWordId,
    foundInDictionary,
    translated,
  ];
}

/// Dữ liệu điền sẵn cho form thêm từ (từ màn tra từ).
class WordDraft extends Equatable {
  const WordDraft({
    required this.term,
    this.meaning = '',
    this.partOfSpeech = PartOfSpeech.other,
    this.ipa,
    this.audioUrl,
    this.examples = const [],
    this.fromDictionary = false,
  });

  final String term;
  final String meaning;
  final PartOfSpeech partOfSpeech;
  final String? ipa;
  final String? audioUrl;
  final List<WordExample> examples;
  final bool fromDictionary;

  @override
  List<Object?> get props => [term, meaning, partOfSpeech, ipa, audioUrl, examples, fromDictionary];
}

enum GrammarIssueKind {
  grammar,
  spelling,
  punctuation,
  style;

  static GrammarIssueKind fromJson(String? value) =>
      values.firstWhere((e) => e.name == value, orElse: () => GrammarIssueKind.grammar);
}

class GrammarIssue extends Equatable {
  const GrammarIssue({
    required this.offset,
    required this.length,
    required this.message,
    required this.replacements,
    required this.kind,
  });

  final int offset;
  final int length;
  final String message;
  final List<String> replacements;
  final GrammarIssueKind kind;

  /// Đoạn bị đánh dấu trong [text]; rỗng nếu vị trí không hợp lệ.
  String fragmentOf(String text) {
    if (offset < 0 || offset + length > text.length) return '';
    return text.substring(offset, offset + length);
  }

  /// Văn bản sau khi thay đoạn lỗi bằng [replacement].
  String applyTo(String text, String replacement) {
    if (offset < 0 || offset + length > text.length) return text;
    return text.replaceRange(offset, offset + length, replacement);
  }

  @override
  List<Object?> get props => [offset, length, message, replacements, kind];
}

enum PracticeType { cloze, sentence, translation }

class PracticeExercise extends Equatable {
  const PracticeExercise({
    required this.wordId,
    required this.type,
    required this.term,
    required this.meaning,
    required this.prompt,
    this.exampleIndex,
    this.answer,
  });

  static const blank = '_____';

  final String wordId;
  final PracticeType type;
  final String term;
  final String meaning;

  /// Câu có chỗ trống (cloze), từ cần dùng (sentence) hoặc câu tiếng Việt (translation).
  final String prompt;
  final int? exampleIndex;

  /// Chỉ có ở bài điền từ.
  final String? answer;

  @override
  List<Object?> get props => [wordId, type, term, meaning, prompt, exampleIndex, answer];
}

/// Kết quả chấm một bài (đặt câu / dịch) từ server.
class PracticeFeedback extends Equatable {
  const PracticeFeedback({
    required this.score,
    required this.usesWord,
    required this.grammarChecked,
    required this.issues,
    this.usedForm,
    this.reference,
    this.similarity,
  });

  final int score;
  final bool usesWord;
  final String? usedForm;
  final bool grammarChecked;
  final List<GrammarIssue> issues;

  /// Câu mẫu: câu gốc tiếng Anh (dịch) hoặc câu ví dụ trong kho (đặt câu).
  final String? reference;
  final double? similarity;

  @override
  List<Object?> get props => [
    score,
    usesWord,
    usedForm,
    grammarChecked,
    issues,
    reference,
    similarity,
  ];
}

abstract interface class PracticeRepository {
  Future<Result<WordLookup>> lookup(String term);

  Future<Result<String>> translate(String text, {String from = 'en', String to = 'vi'});

  Future<Result<List<GrammarIssue>>> checkGrammar(String text);

  Future<Result<List<PracticeExercise>>> getExercises(PracticeType type, {int count = 10});

  Future<Result<PracticeFeedback>> checkSentence(String wordId, String sentence);

  Future<Result<PracticeFeedback>> checkTranslation(String wordId, int exampleIndex, String answer);
}
