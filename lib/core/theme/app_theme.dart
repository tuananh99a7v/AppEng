import 'package:flutter/material.dart';

abstract final class AppColors {
  static const seed = Color(0xFF1565C0);
}

/// Màu ngữ nghĩa ngoài [ColorScheme] (đúng/sai, mức độ nhớ, streak).
/// Mỗi chế độ sáng/tối có bộ riêng để giữ độ tương phản: nền tối dùng tông sáng hơn.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({required this.success, required this.warning, required this.streak});

  final Color success;
  final Color warning;
  final Color streak;

  static const light = AppSemanticColors(
    success: Color(0xFF2E7D32), // green 800
    warning: Color(0xFFE65100), // orange 900
    streak: Color(0xFFF4511E), // deepOrange 600
  );

  static const dark = AppSemanticColors(
    success: Color(0xFF81C784), // green 300
    warning: Color(0xFFFFB74D), // orange 300
    streak: Color(0xFFFF8A65), // deepOrange 300
  );

  @override
  AppSemanticColors copyWith({Color? success, Color? warning, Color? streak}) => AppSemanticColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    streak: streak ?? this.streak,
  );

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      streak: Color.lerp(streak, other.streak, t)!,
    );
  }
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(seedColor: AppColors.seed, brightness: brightness);
    return ThemeData(
      colorScheme: colorScheme,
      extensions: [
        if (brightness == Brightness.dark) AppSemanticColors.dark else AppSemanticColors.light,
      ],
      appBarTheme: const AppBarTheme(centerTitle: true),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
