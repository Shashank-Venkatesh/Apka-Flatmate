import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const yellow = Color(0xFFFFEB3B);
  static const red = Color(0xFFFF5252);
  static const blue = Color(0xFF2196F3);
  static const green = Color(0xFF4CAF50);
  static const orange = Color(0xFFFF9800);
  static const paper = Color(0xFFFFFBEB);
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
}

abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.yellow,
      brightness: Brightness.light,
      surface: AppColors.paper,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.paper,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 38,
          height: 1.05,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.8,
          color: AppColors.black,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          height: 1.1,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: AppColors.black,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.black,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          height: 1.35,
          color: AppColors.black,
        ),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: AppColors.black,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.black,
        thickness: 3,
      ),
      iconTheme: const IconThemeData(color: AppColors.black),
    );
  }
}
