import 'package:app_core/core/error/failures.dart';
import 'package:app_core/core/network/network_guard.dart';
import 'package:app_core/core/utils/result.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final requestOptions = RequestOptions(path: '/test');

  Future<Failure?> failureOf(Object error) async {
    final result = await guard<int>(() async => throw error);
    return switch (result) {
      Err(:final failure) => failure,
      Ok() => null,
    };
  }

  test('returns Ok when call succeeds', () async {
    final result = await guard(() async => 42);
    expect(result.dataOrNull, 42);
  });

  test('maps connection error to NetworkFailure', () async {
    final failure = await failureOf(
      DioException.connectionError(requestOptions: requestOptions, reason: 'offline'),
    );
    expect(failure, isA<NetworkFailure>());
  });

  test('maps 401 to UnauthorizedFailure', () async {
    final failure = await failureOf(
      DioException.badResponse(
        statusCode: 401,
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      ),
    );
    expect(failure, isA<UnauthorizedFailure>());
  });

  test('maps 400 with message to ServerFailure', () async {
    final failure = await failureOf(
      DioException.badResponse(
        statusCode: 400,
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 400,
          data: {'message': 'Invalid credentials'},
        ),
      ),
    );
    expect(failure, const ServerFailure('Invalid credentials', statusCode: 400));
  });
}
