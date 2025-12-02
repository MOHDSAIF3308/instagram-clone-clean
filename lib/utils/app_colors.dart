import 'package:flutter/material.dart';

class AppColors {
  // Instagram brand colors
  static const Color primary = Color(0xFFE1306C); // Instagram pink/red
  static const Color secondary = Color(0xFF0095F6); // Instagram blue

  // Dark theme colors
  static const Color background = Color(0xFF000000); // Pure black
  static const Color surface = Color(0xFF121212); // Slightly lighter black
  static const Color cardBackground = Color(0xFF1E1E1E);
  static const Color divider = Color(0xFF262626);
  static const Color border = Color(0xFF363636);

  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA8A8A8);
  static const Color textTertiary = Color(0xFF737373);

  // Action colors
  static const Color like = Color(0xFFED4956);
  static const Color error = Color(0xFFED4956);
  static const Color success = Color(0xFF4CAF50);

  // Gradient colors (for stories, etc.)
  static const List<Color> storyGradient = [
    Color(0xFFF58529),
    Color(0xFFDD2A7B),
    Color(0xFF8134AF),
    Color(0xFF515BD4),
  ];

  static const List<Color> buttonGradient = [
    Color(0xFF405DE6),
    Color(0xFF5B51D8),
    Color(0xFF833AB4),
    Color(0xFFC13584),
    Color(0xFFE1306C),
    Color(0xFFFD1D1D),
  ];
}

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.primary,
    cardColor: AppColors.cardBackground,
    dividerColor: AppColors.divider,

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.textPrimary),
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.background,
      selectedItemColor: AppColors.textPrimary,
      unselectedItemColor: AppColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      showSelectedLabels: false,
      showUnselectedLabels: false,
    ),

    iconTheme: IconThemeData(color: AppColors.textPrimary),

    textTheme: TextTheme(
      bodyLarge: TextStyle(color: AppColors.textPrimary),
      bodyMedium: TextStyle(color: AppColors.textPrimary),
      bodySmall: TextStyle(color: AppColors.textSecondary),
      headlineLarge: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
      headlineMedium: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
      headlineSmall: TextStyle(color: AppColors.textPrimary),
    ),

    colorScheme: ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
  );
}