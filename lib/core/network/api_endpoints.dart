/// Endpoint của backend AppEngApi (.NET). Xem tài liệu API tại `<baseUrl>/scalar`.
abstract final class ApiEndpoints {
  // Auth
  static const login = '/api/Auth/login';
  static const register = '/api/Auth/register';
  static const refresh = '/api/Auth/refresh';
  static const logout = '/api/Auth/logout';
  static const logoutAll = '/api/Auth/logout-all';
  static const me = '/api/Auth/me';
}
