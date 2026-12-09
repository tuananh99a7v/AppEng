import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/paged_list.dart';
import '../../domain/entities/word.dart';
import '../models/word_models.dart';

class WordsRemoteDataSource {
  const WordsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PagedList<WordSummary>> getWords(WordQuery query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.words,
      queryParameters: WordJson.query(query),
    );
    return PagedList.fromJson(response.data!, WordJson.summary);
  }

  Future<Word> getWord(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.word(id));
    return WordJson.word(response.data!);
  }

  Future<String> createWord(WordInput input) async {
    final response = await _dio.post<String>(ApiEndpoints.words, data: WordJson.input(input));
    return response.data!.replaceAll('"', '');
  }

  Future<void> updateWord(String id, WordInput input) =>
      _dio.put<void>(ApiEndpoints.word(id), data: WordJson.input(input));

  Future<void> deleteWord(String id) => _dio.delete<void>(ApiEndpoints.word(id));

  Future<void> resetProgress(String id) => _dio.post<void>(ApiEndpoints.resetWord(id));

  Future<List<Tag>> getTags() async {
    final response = await _dio.get<List<dynamic>>(ApiEndpoints.tags);
    return response.data!.cast<Map<String, dynamic>>().map(WordJson.tag).toList();
  }
}
