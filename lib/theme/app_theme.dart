import 'package:flutter/material.dart';

// The app colors, so every screen uses the same ones.
class AppColors {
  static const Color primary = Color(0xFF0F766E); // teal
  static const Color accent = Color(0xFFF59E0B); // orange
  static const Color red = Color(0xFFDC2626);
  static const Color green = Color(0xFF15803D);
  static const Color orange = Color(0xFFB45309);
}

// Light theme
ThemeData lightTheme = ThemeData(
  colorSchemeSeed: AppColors.primary,
  brightness: Brightness.light,
  cardTheme: const CardThemeData(margin: EdgeInsets.zero),
);

// Dark theme
ThemeData darkTheme = ThemeData(
  colorSchemeSeed: AppColors.primary,
  brightness: Brightness.dark,
  cardTheme: const CardThemeData(margin: EdgeInsets.zero),
);
