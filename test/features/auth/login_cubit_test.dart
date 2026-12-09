import 'package:app_core/core/error/failures.dart';
import 'package:app_core/core/utils/result.dart';
import 'package:app_core/features/auth/domain/entities/user.dart';
import 'package:app_core/features/auth/domain/usecases/login_usecase.dart';
import 'package:app_core/features/auth/presentation/cubit/login_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

void main() {
  late MockLoginUseCase login;

  const user = User(id: 1, username: 'emilys', email: 'e@x.com', firstName: 'Emily', lastName: 'J');
  const params = LoginParams(username: 'emilys', password: 'pass');

  setUp(() => login = MockLoginUseCase());

  group('LoginCubit', () {
    blocTest<LoginCubit, LoginState>(
      'emits [loading, success] when login succeeds',
      setUp: () => when(() => login(params)).thenAnswer((_) async => const Ok(user)),
      build: () => LoginCubit(login),
      act: (cubit) => cubit.submit(username: 'emilys', password: 'pass'),
      expect: () => const [
        LoginState(status: LoginStatus.loading),
        LoginState(status: LoginStatus.success, user: user),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'emits [loading, failure] when login fails',
      setUp: () => when(
        () => login(params),
      ).thenAnswer((_) async => const Err(ServerFailure('Invalid credentials', statusCode: 400))),
      build: () => LoginCubit(login),
      act: (cubit) => cubit.submit(username: 'emilys', password: 'pass'),
      expect: () => const [
        LoginState(status: LoginStatus.loading),
        LoginState(
          status: LoginStatus.failure,
          failure: ServerFailure('Invalid credentials', statusCode: 400),
        ),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'toggles password visibility',
      build: () => LoginCubit(login),
      act: (cubit) => cubit.togglePasswordVisibility(),
      expect: () => const [LoginState(obscurePassword: false)],
    );
  });
}
