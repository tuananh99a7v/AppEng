import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';

/// Chỉ hiển thị [child] khi user hiện tại có [permission] (Administrator luôn có).
/// Chỉ để ẩn/hiện UI — server vẫn kiểm tra quyền ở mọi API.
///
/// ```dart
/// PermissionGate(
///   permission: Permissions.vocabularyCreate,
///   child: FloatingActionButton(onPressed: _add, child: const Icon(Icons.add)),
/// )
/// ```
class PermissionGate extends StatelessWidget {
  const PermissionGate({required this.permission, required this.child, this.fallback, super.key});

  final String permission;
  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final allowed = context.select((AuthBloc bloc) => bloc.state.user?.can(permission) ?? false);
    return allowed ? child : (fallback ?? const SizedBox.shrink());
  }
}
