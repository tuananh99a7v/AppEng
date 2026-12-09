import 'package:app_core/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mỗi chế độ có bộ màu ngữ nghĩa riêng', () {
    expect(AppTheme.light.extension<AppSemanticColors>(), AppSemanticColors.light);
    expect(AppTheme.dark.extension<AppSemanticColors>(), AppSemanticColors.dark);
  });

  test('màu ngữ nghĩa đủ tương phản trên nền (WCAG >= 3:1)', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final surface = theme.colorScheme.surface;
      final semantic = theme.extension<AppSemanticColors>()!;
      for (final c in [semantic.success, semantic.warning, semantic.streak]) {
        final l1 = c.computeLuminance(), l2 = surface.computeLuminance();
        final ratio = (l1 > l2 ? l1 + 0.05 : l2 + 0.05) / (l1 > l2 ? l2 + 0.05 : l1 + 0.05);
        expect(ratio, greaterThanOrEqualTo(3), reason: '${theme.brightness} $c');
      }
    }
  });
}
