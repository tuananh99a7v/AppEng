/// Endpoint của backend AppEngApi (.NET). Xem tài liệu API tại `<baseUrl>/scalar`.
abstract final class ApiEndpoints {
  // Auth
  static const login = '/api/Auth/login';
  static const register = '/api/Auth/register';
  static const refresh = '/api/Auth/refresh';
  static const logout = '/api/Auth/logout';
  static const logoutAll = '/api/Auth/logout-all';
  static const me = '/api/Auth/me';

  // Từ vựng
  static const words = '/api/Words';
  static String word(String id) => '/api/Words/$id';
  static String resetWord(String id) => '/api/Words/$id/reset';
  static const tags = '/api/Tags';

  // Ôn tập & tiến độ
  static const reviewQueue = '/api/Reviews/queue';
  static const reviews = '/api/Reviews';
  static const statsSummary = '/api/Stats/summary';
  static const statsDaily = '/api/Stats/daily';
  static const settings = '/api/Settings';

  // Tra từ, dịch, ngữ pháp, bài tập
  static const lookup = '/api/Language/lookup';
  static const translate = '/api/Language/translate';
  static const grammar = '/api/Language/grammar';
  static const practiceExercises = '/api/Practice/exercises';
  static const practiceSentenceCheck = '/api/Practice/sentence/check';
  static const practiceTranslationCheck = '/api/Practice/translation/check';
}
