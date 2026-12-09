import 'package:equatable/equatable.dart';

/// Loại từ — tên khớp với enum `PartOfSpeech` ở backend (JSON camelCase).
enum PartOfSpeech {
  other('—'),
  noun('n.'),
  verb('v.'),
  adjective('adj.'),
  adverb('adv.'),
  pronoun('pron.'),
  preposition('prep.'),
  conjunction('conj.'),
  interjection('interj.'),
  phrase('phr.'),
  idiom('idiom'),
  phrasalVerb('phr. v.');

  const PartOfSpeech(this.abbreviation);

  final String abbreviation;

  static PartOfSpeech fromJson(String? value) =>
      PartOfSpeech.values.firstWhere((e) => e.name == value, orElse: () => PartOfSpeech.other);
}

/// Mức độ nhớ của một từ.
enum LearningStatus {
  newWord('new'),
  learning('learning'),
  review('review'),
  mature('mature');

  const LearningStatus(this.apiName);

  final String apiName;

  static LearningStatus fromJson(String? value) => LearningStatus.values.firstWhere(
    (e) => e.apiName == value,
    orElse: () => LearningStatus.newWord,
  );
}

class WordExample extends Equatable {
  const WordExample({required this.text, this.translation});

  final String text;
  final String? translation;

  @override
  List<Object?> get props => [text, translation];
}

/// Một dòng trong danh sách từ.
class WordSummary extends Equatable {
  const WordSummary({
    required this.id,
    required this.term,
    required this.partOfSpeech,
    required this.meaning,
    required this.status,
    required this.created,
    this.ipa,
    this.tags = const [],
    this.due,
  });

  final String id;
  final String term;
  final String? ipa;
  final PartOfSpeech partOfSpeech;
  final String meaning;
  final List<String> tags;
  final LearningStatus status;
  final DateTime? due;
  final DateTime created;

  @override
  List<Object?> get props => [id, term, ipa, partOfSpeech, meaning, tags, status, due, created];
}

/// Chi tiết một từ.
class Word extends Equatable {
  const Word({
    required this.id,
    required this.term,
    required this.partOfSpeech,
    required this.meaning,
    required this.status,
    this.ipa,
    this.examples = const [],
    this.note,
    this.audioUrl,
    this.tags = const [],
    this.due,
    this.intervalDays = 0,
    this.lapses = 0,
  });

  final String id;
  final String term;
  final String? ipa;
  final PartOfSpeech partOfSpeech;
  final String meaning;
  final List<WordExample> examples;
  final String? note;
  final String? audioUrl;
  final List<String> tags;
  final LearningStatus status;
  final DateTime? due;
  final int intervalDays;
  final int lapses;

  WordInput toInput() => WordInput(
    term: term,
    meaning: meaning,
    partOfSpeech: partOfSpeech,
    ipa: ipa,
    examples: examples,
    note: note,
    audioUrl: audioUrl,
    tags: tags,
  );

  @override
  List<Object?> get props => [
    id,
    term,
    ipa,
    partOfSpeech,
    meaning,
    examples,
    note,
    audioUrl,
    tags,
    status,
    due,
    intervalDays,
    lapses,
  ];
}

/// Dữ liệu nhập khi thêm / sửa từ.
class WordInput extends Equatable {
  const WordInput({
    required this.term,
    required this.meaning,
    this.partOfSpeech = PartOfSpeech.other,
    this.ipa,
    this.examples = const [],
    this.note,
    this.audioUrl,
    this.tags = const [],
    this.fromDictionary = false,
  });

  final String term;
  final String meaning;
  final PartOfSpeech partOfSpeech;
  final String? ipa;
  final List<WordExample> examples;
  final String? note;
  final String? audioUrl;
  final List<String> tags;

  /// Lấy từ màn tra từ điển (lưu nguồn để thống kê sau này). Chỉ có tác dụng khi thêm mới.
  final bool fromDictionary;

  @override
  List<Object?> get props => [
    term,
    meaning,
    partOfSpeech,
    ipa,
    examples,
    note,
    audioUrl,
    tags,
    fromDictionary,
  ];
}

enum WordSort { newest, oldest, term, due }

/// Điều kiện lọc danh sách từ.
class WordQuery extends Equatable {
  const WordQuery({
    this.search,
    this.tag,
    this.status,
    this.sort = WordSort.newest,
    this.page = 1,
    this.pageSize = 20,
  });

  final String? search;
  final String? tag;
  final LearningStatus? status;
  final WordSort sort;
  final int page;
  final int pageSize;

  WordQuery copyWith({
    String? Function()? search,
    String? Function()? tag,
    LearningStatus? Function()? status,
    WordSort? sort,
    int? page,
  }) {
    return WordQuery(
      search: search != null ? search() : this.search,
      tag: tag != null ? tag() : this.tag,
      status: status != null ? status() : this.status,
      sort: sort ?? this.sort,
      page: page ?? this.page,
      pageSize: pageSize,
    );
  }

  @override
  List<Object?> get props => [search, tag, status, sort, page, pageSize];
}

class Tag extends Equatable {
  const Tag({required this.id, required this.name, this.color, this.wordCount = 0});

  final String id;
  final String name;
  final String? color;
  final int wordCount;

  @override
  List<Object?> get props => [id, name, color, wordCount];
}
