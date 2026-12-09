import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/login_usecase.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._login) : super(const LoginState());

  final LoginUseCase _login;

  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  Future<void> submit({required String username, required String password}) async {
    if (state.status == LoginStatus.loading) return;
    emit(state.copyWith(status: LoginStatus.loading));

    final result = await _login(LoginParams(username: username, password: password));
    result.fold(
      (failure) => emit(state.copyWith(status: LoginStatus.failure, failure: failure)),
      (user) => emit(state.copyWith(status: LoginStatus.success, user: user)),
    );
  }
}
