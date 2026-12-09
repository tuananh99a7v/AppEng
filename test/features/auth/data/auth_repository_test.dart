import 'package:app_core/core/config/env.dart';
import 'package:app_core/core/error/failures.dart';
import 'package:app_core/core/utils/result.dart';
import 'package:app_core/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:app_core/features/auth/data/models/user_model.dart';
import 'package:app_core/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:app_core/features/auth/domain/entities/user.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fakes.dart';

class MockRemote extends Mock implements AuthRemoteDataSource {}

void main() {
  late MockRemote remote;
  late FakeTokenStorage storage;
  late AuthRepositoryImpl repository;

  const me = UserModel(
    id: 'u1',
    email: 'a@b.c',
    userName: 'a@b.c',
    roles: ['Learner'],
    permissions: ['Vocabulary.View'],
    isAdministrator: false,
  );

  setUpAll(() => Env.current = Env.dev); // AppLogger đọc Env.current

  setUp(() {
    remote = MockRemote();
    storage = FakeTokenStorage();
    repository = AuthRepositoryImpl(remoteDataSource: remote, tokenStorage: storage);
  });

  test('login saves tokens and returns user with permissions', () async {
    when(
      () => remote.login(email: 'a@b.c', password: 'pw'),
    ).thenAnswer((_) async => const AuthTokensModel(accessToken: 'at', refreshToken: 'rt'));
    when(() => remote.getMe()).thenAnswer((_) async => me);

    final result = await repository.login(email: 'a@b.c', password: 'pw');

    expect(result.dataOrNull?.permissions, {'Vocabulary.View'});
    expect(await storage.accessToken, 'at');
    expect(await storage.refreshToken, 'rt');
  });

  test('login 401 maps to InvalidCredentialsFailure', () async {
    final options = RequestOptions(path: '/api/Auth/login');
    when(
      () => remote.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(
      DioException.badResponse(
        statusCode: 401,
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 401),
      ),
    );

    final result = await repository.login(email: 'a@b.c', password: 'wrong');

    expect(
      result,
      isA<Err<User>>().having((e) => e.failure, 'failure', isA<InvalidCredentialsFailure>()),
    );
  });

  test('logout revokes on server and clears local tokens', () async {
    await storage.saveTokens(accessToken: 'at', refreshToken: 'rt');
    when(() => remote.logout(refreshToken: 'rt')).thenAnswer((_) async {});

    await repository.logout();

    verify(() => remote.logout(refreshToken: 'rt')).called(1);
    expect(await storage.accessToken, isNull);
  });

  test('logout still clears local tokens when server is unreachable', () async {
    await storage.saveTokens(accessToken: 'at', refreshToken: 'rt');
    when(
      () => remote.logout(refreshToken: any(named: 'refreshToken')),
    ).thenThrow(DioException.connectionError(requestOptions: RequestOptions(), reason: 'offline'));

    final result = await repository.logout();

    expect(result.isOk, isTrue);
    expect(await storage.refreshToken, isNull);
  });
}
