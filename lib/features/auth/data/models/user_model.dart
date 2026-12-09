import '../../domain/entities/user.dart';

/// Response của `GET /api/Auth/me`.
class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.userName,
    required this.roles,
    required this.permissions,
    required this.isAdministrator,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      roles: (json['roles'] as List<dynamic>? ?? const []).cast<String>(),
      permissions: (json['permissions'] as List<dynamic>? ?? const []).cast<String>(),
      isAdministrator: json['isAdministrator'] as bool? ?? false,
    );
  }

  final String id;
  final String email;
  final String userName;
  final List<String> roles;
  final List<String> permissions;
  final bool isAdministrator;

  User toEntity() => User(
    id: id,
    email: email,
    userName: userName,
    roles: List.unmodifiable(roles),
    permissions: Set.unmodifiable(permissions),
    isAdministrator: isAdministrator,
  );
}

/// Response của login / register / refresh.
class AuthTokensModel {
  const AuthTokensModel({required this.accessToken, required this.refreshToken});

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
    );
  }

  final String accessToken;
  final String refreshToken;
}
