import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../config/env.dart';
import '../storage/token_storage.dart';
import 'interceptors/auth_interceptor.dart';
import 'session_events.dart';

abstract final class DioClient {
  static Dio create({
    required Env env,
    required TokenStorage tokenStorage,
    required SessionEvents sessionEvents,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: env.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      AuthInterceptor(dio: dio, tokenStorage: tokenStorage, sessionEvents: sessionEvents),
    );

    if (env.enableLog) {
      dio.interceptors.add(PrettyDioLogger(requestHeader: true, requestBody: true, compact: true));
    }

    return dio;
  }
}
