part of 'login_cubit.dart';

enum LoginStatus { initial, loading, success, failure }

final class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.obscurePassword = true,
    this.user,
    this.failure,
  });

  final LoginStatus status;
  final bool obscurePassword;
  final User? user;
  final Failure? failure;

  LoginState copyWith({LoginStatus? status, bool? obscurePassword, User? user, Failure? failure}) {
    return LoginState(
      status: status ?? this.status,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      user: user ?? this.user,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, obscurePassword, user, failure];
}
