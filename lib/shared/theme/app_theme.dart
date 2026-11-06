import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFFAF7F0);
  static const Color boardSurface = Color(0xFFFFFFFF);
  static const Color boardBorder = Color(0xFFE0D9C8);
  static const Color divider = Color(0xFFDDD5C0);

  // Left hand: Blue (color-blind friendly cerulean)
  static const Color leftPrimary = Color(0xFF1E88E5);
  static const Color leftLight = Color(0xFFBBDEFB);
  static const Color leftGlow = Color(0xFF42A5F5);

  // Right hand: Red / Coral
  static const Color rightPrimary = Color(0xFFE53935);
  static const Color rightLight = Color(0xFFFFCDD2);
  static const Color rightGlow = Color(0xFFEF5350);

  // Shared accents
  static const Color textDark = Color(0xFF2D3142);
  static const Color textMuted = Color(0xFF9094A6);
  static const Color accentGold = Color(0xFFFFB300);
  static const Color accentOrange = Color(0xFFFB8C00);
  static const Color accentGreen = Color(0xFF43A047);
  static const Color eraseAmber = Color(0xFFFF9800);
  static const Color successGreen = Color(0xFF43A047);
  static const Color offTrackOrange = Color(0xFFFB8C00);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Fredoka',
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.leftPrimary,
        primary: AppColors.leftPrimary,
        secondary: AppColors.rightPrimary,
        surface: AppColors.boardSurface,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'Fredoka',
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Fredoka',
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Fredoka',
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Fredoka',
          color: AppColors.textDark,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Fredoka',
          color: AppColors.textDark,
        ),
      ),
    );
  }
}
