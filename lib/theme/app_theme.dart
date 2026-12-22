import 'package:flutter/material.dart';

/// The approved "mazedaar" palette — flat solid colours, no gradients.
class AppColors {
  static const cream = Color(0xFFFFF7ED);
  static const red = Color(0xFFDC2626);
  static const yellow = Color(0xFFFDE047);
  static const brown = Color(0xFF431407);
  static const softBrown = Color(0xFF9A3412);
  static const peach = Color(0xFFFFEDD5);
  static const green = Color(0xFF16A34A);

  static const categoryTile = <String, Color>{
    'All': Color(0xFFFFEDD5),
    'Chicken': Color(0xFFFEE2E2),
    'Beef': Color(0xFFFECACA),
    'Seafood': Color(0xFFDBEAFE),
    'Pasta': Color(0xFFFEF3C7),
    'Dessert': Color(0xFFFCE7F3),
    'Vegetarian': Color(0xFFDCFCE7),
  };

  static const categoryEmoji = <String, String>{
    'All': '🍽️',
    'Chicken': '🍗',
    'Beef': '🥩',
    'Seafood': '🍤',
    'Pasta': '🍝',
    'Dessert': '🍰',
    'Vegetarian': '🥗',
  };
}

ThemeData appTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.red,
      surface: AppColors.cream,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        color: AppColors.brown,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.6,
      ),
      titleLarge: TextStyle(
        color: AppColors.brown,
        fontWeight: FontWeight.w900,
      ),
      bodyMedium: TextStyle(
        color: AppColors.brown,
        fontFamilyFallback: ['Noto Color Emoji'],
      ),
    ),
  );
}
