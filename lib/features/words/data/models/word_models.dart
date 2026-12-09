import '../../domain/entities/word.dart';

abstract final class WordJson {
  static WordExample example(Map<String, dynamic> json) =>
      WordExample(text: json['text'] as String, translation: json['translation'] as String?);

  static List<String> _strings(Object? value) =>
      (value as List<dynamic>? ?? const []).cast<String>();

  static DateTime? _date(Object? value) => value == null ? null : DateTime.parse(value as String);

  static WordSummary summary(Map<String, dynamic> json) => WordSummary(
    id: json['id'] as String,
    term: json['term'] as String,
    ipa: json['ipa'] as String?,
    partOfSpeech: PartOfSpeech.fromJson(json['partOfSpeech'] as String?),
    meaning: json['meaning'] as String,
    tags: _strings(json['tags']),
    status: LearningStatus.fromJson(json['status'] as String?),
    due: _date(json['due']),
    created: DateTime.parse(json['created'] as String),
  );

  static Word word(Map<String, dynamic> json) => Word(
    id: json['id'] as String,
    term: json['term'] as String,
    ipa: json['ipa'] as String?,
    partOfSpeech: PartOfSpeech.fromJson(json['partOfSpeech'] as String?),
    meaning: json['meaning'] as String,
    examples: (json['examples'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(example)
        .toList(),
    note: json['note'] as String?,
    audioUrl: json['audioUrl'] as String?,
    tags: _strings(json['tags']),
    status: LearningStatus.fromJson(json['status'] as String?),
    due: _date(json['due']),
    intervalDays: json['intervalDays'] as int? ?? 0,
    lapses: json['lapses'] as int? ?? 0,
  );

  static Tag tag(Map<String, dynamic> json) => Tag(
    id: json['id'] as String,
    name: json['name'] as String,
    color: json['color'] as String?,
    wordCount: json['wordCount'] as int? ?? 0,
  );

  static Map<String, dynamic> input(WordInput input) => {
    'term': input.term.trim(),
    'meaning': input.meaning.trim(),
    'partOfSpeech': input.partOfSpeech.name,
    'ipa': _nullIfBlank(input.ipa),
    'examples': [
      for (final e in input.examples)
        if (e.text.trim().isNotEmpty)
          {'text': e.text.trim(), 'translation': _nullIfBlank(e.translation)},
    ],
    'note': _nullIfBlank(input.note),
    'audioUrl': _nullIfBlank(input.audioUrl),
    'tags': input.tags,
    'source': input.fromDictionary ? 'dictionary' : 'manual',
  };

  static Map<String, dynamic> query(WordQuery query) => {
    if (query.search?.trim().isNotEmpty ?? false) 'search': query.search!.trim(),
    if (query.tag != null) 'tag': query.tag,
    if (query.status != null) 'status': query.status!.apiName,
    'sort': query.sort.name,
    'page': query.page,
    'pageSize': query.pageSize,
  };

  static String? _nullIfBlank(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value.trim();
}
