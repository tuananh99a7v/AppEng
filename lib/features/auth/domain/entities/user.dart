import 'package:equatable/equatable.dart';

/// User đang đăng nhập, kèm role và permission thực tế (lấy từ `GET /api/Auth/me`).
class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    required this.userName,
    this.roles = const [],
    this.permissions = const {},
    this.isAdministrator = false,
  });

  final String id;
  final String email;
  final String userName;
  final List<String> roles;
  final Set<String> permissions;

  /// Administrator có mọi quyền.
  final bool isAdministrator;

  String get displayName => userName.isNotEmpty ? userName : email;

  /// Có quyền [permission] không (xem `Permissions`). Chỉ dùng để ẩn/hiện UI —
  /// server luôn kiểm tra lại quyền ở mọi API.
  bool can(String permission) => isAdministrator || permissions.contains(permission);

  @override
  List<Object?> get props => [id, email, userName, roles, permissions, isAdministrator];
}
