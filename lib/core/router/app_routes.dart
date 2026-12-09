abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const words = '/words';
  static const newWord = '/words/new';
  static String wordDetail(String id) => '/words/$id';
  static const stats = '/stats';
  static const settings = '/settings';
  static const reviewPath = '/review';
  static String review(String mode) => '/review?mode=$mode';
}
