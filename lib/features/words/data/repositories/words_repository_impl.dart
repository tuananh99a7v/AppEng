import '../../../../core/network/network_guard.dart';
import '../../../../core/utils/paged_list.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/word.dart';
import '../../domain/repositories/words_repository.dart';
import '../datasources/words_remote_data_source.dart';

class WordsRepositoryImpl implements WordsRepository {
  const WordsRepositoryImpl(this._remote);

  final WordsRemoteDataSource _remote;

  @override
  Future<Result<PagedList<WordSummary>>> getWords(WordQuery query) =>
      guard(() => _remote.getWords(query));

  @override
  Future<Result<Word>> getWord(String id) => guard(() => _remote.getWord(id));

  @override
  Future<Result<String>> createWord(WordInput input) => guard(() => _remote.createWord(input));

  @override
  Future<Result<void>> updateWord(String id, WordInput input) =>
      guard(() => _remote.updateWord(id, input));

  @override
  Future<Result<void>> deleteWord(String id) => guard(() => _remote.deleteWord(id));

  @override
  Future<Result<void>> resetProgress(String id) => guard(() => _remote.resetProgress(id));

  @override
  Future<Result<List<Tag>>> getTags() => guard(_remote.getTags);
}
