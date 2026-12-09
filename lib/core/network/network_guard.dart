import 'dart:io';

import 'package:dio/dio.dart';

import '../error/exceptions.dart';
import '../error/failures.dart';
import '../utils/logger.dart';
import '../utils/result.dart';

/// Bọc mọi lời gọi tầng data trong repository:
/// bắt exception (Dio, custom...) và chuyển thành [Failure].
///
/// ```dart
/// Future<Result<User>> getMe() => guard(() async => (await _remote.getMe()).toEntity());
/// ```
Future<Result<T>> guard<T>(Future<T> Function() call) async {
  try {
    return Ok(await call());
  } on DioException catch (e) {
    return Err(_mapDioException(e));
  } on ServerException catch (e) {
    return Err(ServerFailure(e.message, statusCode: e.statusCode));
  } on NetworkException catch (e) {
    return Err(NetworkFailure(e.message));
  } on UnauthorizedException catch (e) {
    return Err(UnauthorizedFailure(e.message));
  } on CacheException catch (e) {
    return Err(CacheFailure(e.message));
  } catch (e, st) {
    AppLogger.e('Unhandled error', error: e, stackTrace: st);
    return Err(UnknownFailure(e.toString()));
  }
}

Failure _mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      if (statusCode == HttpStatus.unauthorized) {
        return UnauthorizedFailure(_extractMessage(e) ?? 'Unauthorized');
      }
      if (statusCode == HttpStatus.forbidden) {
        return ForbiddenFailure(_extractMessage(e) ?? 'Forbidden');
      }
      return ServerFailure(_extractMessage(e) ?? 'Server error', statusCode: statusCode);
    case DioExceptionType.cancel:
      return const UnknownFailure('Request cancelled');
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      if (e.error is SocketException) return const NetworkFailure();
      return UnknownFailure(e.message ?? 'Unknown error');
  }
}

/// Đọc message lỗi từ response. Backend trả ProblemDetails (RFC 9110):
/// `{ "title": ..., "detail": ..., "errors": { "Email": ["..."] } }`.
String? _extractMessage(DioException e) {
  final data = e.response?.data;
  if (data is Map<String, dynamic>) {
    final errors = data['errors'];
    if (errors is Map<String, dynamic>) {
      final messages = errors.values
          .whereType<List<dynamic>>()
          .expand((m) => m)
          .whereType<String>();
      if (messages.isNotEmpty) return messages.join('\n');
    }
    return data['detail'] as String? ??
        data['title'] as String? ??
        data['message'] as String? ??
        data['error'] as String?;
  }
  return e.response?.statusMessage;
}
