import 'dart:io';

import 'package:dio/dio.dart';

import '../../storage/token_storage.dart';
import '../api_endpoints.dart';
import '../session_events.dart';

/// - Gắn `Authorization: Bearer <token>` vào mọi request (trừ khi `skipAuth`).
/// - Khi gặp 401: refresh token một lần rồi retry request gốc.
///   Dùng [QueuedInterceptor] để nhiều request 401 đồng thời chỉ refresh 1 lần.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required Dio dio,
    required TokenStorage tokenStorage,
    required SessionEvents sessionEvents,
  }) : _dio = dio,
       _tokenStorage = tokenStorage,
       _sessionEvents = sessionEvents,
       _refreshDio = Dio(BaseOptions(baseUrl: dio.options.baseUrl));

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
        options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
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

    final newToken = await _refreshToken();
    if (newToken == null) {
      await _tokenStorage.clear();
      _sessionEvents.notifyExpired();
      return handler.next(err);
    }

    try {
      options
        ..headers[HttpHeaders.authorizationHeader] = 'Bearer $newToken'
        ..extra[_retriedKey] = true;
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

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
        refreshToken: data['refreshToken'] as String?,
      );
      return accessToken;
    } catch (_) {
      return null;
    }
  }
}
