import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF0B1F45);
  static const gold = Color(0xFFD9A62E);
  static const white = Color(0xFFFFFFFF);
  static const lightGray = Color(0xFFF3F5F9);
  static const darkBg = Color(0xFF0E1726);
  static const darkSurface = Color(0xFF172238);
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.white;
    final muted = isDark ? Colors.white70 : AppColors.navy.withOpacity(.6);

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? AppColors.gold : AppColors.navy,
      onPrimary: isDark ? AppColors.navy : AppColors.white,
      secondary: AppColors.gold,
      surface: surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? AppColors.darkBg : AppColors.lightGray,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: AppColors.gold.withOpacity(.22),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? AppColors.gold : muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.bold
                : FontWeight.normal,
            color: states.contains(WidgetState.selected)
                ? (isDark ? AppColors.gold : AppColors.navy)
                : muted,
          ),
        ),
      ),
    );
  }
}
