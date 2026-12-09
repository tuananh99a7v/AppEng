abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const words = '/words';
  static const newWord = '/words/new';
  static String wordDetail(String id) => '/words/$id';
  static const practice = '/practice';
  static const lookupPath = '/lookup';
  static String lookup([String? term]) =>
      term == null ? lookupPath : '$lookupPath?term=${Uri.encodeQueryComponent(term)}';
  static const grammar = '/grammar';
  static const practiceSessionPath = '/practice-session';
  static String practiceSession(String type) => '$practiceSessionPath?type=$type';
  static const stats = '/stats';
  static const settings = '/settings';
  static const reviewPath = '/review';
  static String review(String mode) => '/review?mode=$mode';
}
