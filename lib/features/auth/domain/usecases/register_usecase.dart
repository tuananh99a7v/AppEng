import 'package:equatable/equatable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase implements UseCase<User, RegisterParams> {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<User>> call(RegisterParams params) => _repository.register(
    email: params.email.trim(),
    password: params.password,
    inviteCode: params.inviteCode.trim().isEmpty ? null : params.inviteCode.trim(),
  );
}

class RegisterParams extends Equatable {
  const RegisterParams({required this.email, required this.password, required this.inviteCode});

  final String email;
  final String password;
  final String inviteCode;

  @override
  List<Object?> get props => [email, password, inviteCode];
}
