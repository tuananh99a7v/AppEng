import 'dart:io';

import 'package:dio/dio.dart';

import '../../storage/token_storage.dart';
import '../api_endpoints.dart';
import '../session_events.dart';

/// - Gắn `Authorization: Bearer <access token JWT>` vào mọi request (trừ khi `skipAuth`).
/// - Khi gặp 401: refresh token rồi retry request gốc một lần.
///
/// Backend dùng refresh token rotation: mỗi refresh token chỉ dùng được MỘT lần, gửi lại token cũ
/// sẽ bị coi là đánh cắp và huỷ cả phiên. Vì vậy:
/// - [QueuedInterceptor] xử lý lần lượt từng lỗi 401;
/// - request nào mang access token cũ mà token đã được làm mới bởi request trước ⇒ chỉ retry,
///   không refresh lần nữa.
/// - Chỉ đăng xuất khi server từ chối refresh token (400/401); lỗi mạng thì giữ phiên.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required Dio dio,
    required TokenStorage tokenStorage,
    required SessionEvents sessionEvents,
    Dio? refreshDio,
  }) : _dio = dio,
       _tokenStorage = tokenStorage,
       _sessionEvents = sessionEvents,
       _refreshDio =
           refreshDio ??
           Dio(
             BaseOptions(
               baseUrl: dio.options.baseUrl,
               connectTimeout: dio.options.connectTimeout,
               receiveTimeout: dio.options.receiveTimeout,
               contentType: Headers.jsonContentType,
             ),
           );

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStorage _tokenStorage;
  final SessionEvents _sessionEvents;

  static const skipAuthKey = 'skipAuth';
  static const _retriedKey = 'retried';

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra[skipAuthKey] != true) {
      final token = await _tokenStorage.accessToken;
      if (token != null) {
        options.headers[HttpHeaders.authorizationHeader] = _bearer(token);
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == HttpStatus.unauthorized;
    if (!isUnauthorized ||
        options.extra[skipAuthKey] == true ||
        options.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    // Access token đã được request khác làm mới trong lúc request này chờ ⇒ chỉ cần retry.
    final currentToken = await _tokenStorage.accessToken;
    final sentHeader = options.headers[HttpHeaders.authorizationHeader];
    if (currentToken != null && sentHeader != _bearer(currentToken)) {
      return _retry(options, currentToken, handler, err);
    }

    final String? newToken;
    try {
      newToken = await _refreshToken();
    } on DioException {
      // Lỗi mạng / server lỗi khi refresh: giữ phiên, trả lỗi gốc để UI báo lỗi mạng.
      return handler.next(err);
    }

    if (newToken == null) {
      await _tokenStorage.clear();
      _sessionEvents.notifyExpired();
      return handler.next(err);
    }

    return _retry(options, newToken, handler, err);
  }

  Future<void> _retry(
    RequestOptions options,
    String token,
    ErrorInterceptorHandler handler,
    DioException original,
  ) async {
    try {
      options
        ..headers[HttpHeaders.authorizationHeader] = _bearer(token)
        ..extra[_retriedKey] = true;
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// Trả về access token mới; `null` nếu server từ chối refresh token (phiên đã hết).
  /// Ném [DioException] khi lỗi mạng / lỗi server khác.
  Future<String?> _refreshToken() async {
    final refreshToken = await _tokenStorage.refreshToken;
    if (refreshToken == null) return null;

    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,
        data: {'refreshToken': refreshToken},
      );
      final data = response.data!;
      final accessToken = data['accessToken'] as String;
      await _tokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: data['refreshToken'] as String,
      );
      return accessToken;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == HttpStatus.unauthorized || status == HttpStatus.badRequest) return null;
      rethrow;
    }
  }

  static String _bearer(String token) => 'Bearer $token';
}
