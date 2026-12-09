import 'package:flutter/material.dart';

import '../../../../core/extensions/context_ext.dart';

/// Màn hình chính — placeholder, sẽ thay bằng nội dung học tiếng Anh.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.home)),
      body: const SizedBox.shrink(),
    );
  }
}
