import '../../../../core/utils/paged_list.dart';
import '../../../../core/utils/result.dart';
import '../entities/word.dart';

abstract interface class WordsRepository {
  Future<Result<PagedList<WordSummary>>> getWords(WordQuery query);

  Future<Result<Word>> getWord(String id);

  /// Trùng từ + loại từ đã có ⇒ `ServerFailure` (409) kèm thông báo từ server.
  Future<Result<String>> createWord(WordInput input);

  Future<Result<void>> updateWord(String id, WordInput input);

  Future<Result<void>> deleteWord(String id);

  /// Học lại từ đầu (đưa về trạng thái "mới").
  Future<Result<void>> resetProgress(String id);

  Future<Result<List<Tag>>> getTags();
}
