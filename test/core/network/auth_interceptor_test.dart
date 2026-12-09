import 'package:app_core/core/network/api_endpoints.dart';
import 'package:app_core/core/network/interceptors/auth_interceptor.dart';
import 'package:app_core/core/network/session_events.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeTokenStorage storage;
  late SessionEvents sessionEvents;
  late int refreshCalls;
  late int sessionExpiredCount;

  /// Server giả: /me cần "Bearer new"; /refresh do [onRefresh] quyết định.
  Dio buildDio(Future<ResponseBody> Function() onRefresh) {
    final adapter = FakeAdapter((options) async {
      if (options.path == ApiEndpoints.refresh) {
        refreshCalls++;
        return onRefresh();
      }
      final auth = options.headers['Authorization'];
      return auth == 'Bearer new' ? jsonBody(200, {'ok': true}) : jsonBody(401, null);
    });

    final dio = Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter;
    final refreshDio = Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokenStorage: storage,
        sessionEvents: sessionEvents,
        refreshDio: refreshDio,
      ),
    );
    return dio;
  }

  setUp(() {
    storage = FakeTokenStorage(accessToken: 'old', refreshToken: 'r1');
    sessionEvents = SessionEvents();
    refreshCalls = 0;
    sessionExpiredCount = 0;
    sessionEvents.onExpired.listen((_) => sessionExpiredCount++);
  });

  test('concurrent 401s refresh only once (refresh token rotation safe)', () async {
    final dio = buildDio(() async => jsonBody(200, {'accessToken': 'new', 'refreshToken': 'r2'}));

    final responses = await Future.wait([
      dio.get<dynamic>(ApiEndpoints.me),
      dio.get<dynamic>(ApiEndpoints.me),
      dio.get<dynamic>(ApiEndpoints.me),
    ]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(refreshCalls, 1);
    expect(await storage.accessToken, 'new');
    expect(await storage.refreshToken, 'r2');
    expect(sessionExpiredCount, 0);
  });

  test('rejected refresh token clears tokens and ends the session', () async {
    final dio = buildDio(() async => jsonBody(401, null));

    await expectLater(dio.get<dynamic>(ApiEndpoints.me), throwsA(isA<DioException>()));
    await Future<void>.delayed(Duration.zero);

    expect(await storage.accessToken, isNull);
    expect(await storage.refreshToken, isNull);
    expect(sessionExpiredCount, 1);
  });

  test('network error while refreshing keeps the session', () async {
    final dio = buildDio(
      () async => throw DioException.connectionError(
        requestOptions: RequestOptions(path: ApiEndpoints.refresh),
        reason: 'offline',
      ),
    );

    await expectLater(dio.get<dynamic>(ApiEndpoints.me), throwsA(isA<DioException>()));
    await Future<void>.delayed(Duration.zero);

    expect(await storage.refreshToken, 'r1');
    expect(sessionExpiredCount, 0);
  });
}
