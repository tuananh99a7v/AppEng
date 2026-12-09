import 'package:flutter/material.dart';

import '../../../../core/extensions/context_ext.dart';

/// Hiển thị trong lúc AuthBloc kiểm tra phiên đăng nhập (AuthStatus.unknown).
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.flutter_dash, size: 96, color: context.colors.primary),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
