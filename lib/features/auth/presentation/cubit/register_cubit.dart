import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/register_usecase.dart';

enum RegisterStatus { initial, loading, success, failure }

final class RegisterState extends Equatable {
  const RegisterState({this.status = RegisterStatus.initial, this.user, this.failure});

  final RegisterStatus status;
  final User? user;
  final Failure? failure;

  @override
  List<Object?> get props => [status, user, failure];
}

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final RegisterUseCase _register;

  Future<void> submit({
    required String email,
    required String password,
    required String inviteCode,
  }) async {
    if (state.status == RegisterStatus.loading) return;
    emit(const RegisterState(status: RegisterStatus.loading));

    final result = await _register(
      RegisterParams(email: email, password: password, inviteCode: inviteCode),
    );
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => RegisterState(status: RegisterStatus.failure, failure: failure),
        (user) => RegisterState(status: RegisterStatus.success, user: user),
      ),
    );
  }
}
