import 'package:flutter/material.dart';

/// Jagruthi colour system: light blue base with deep-navy and amber contrast.
class AppColors {
  static const sky = Color(0xFF3A9AD9); // primary light blue
  static const skyLight = Color(0xFFE8F4FC); // page background
  static const skySoft = Color(0xFFCFE7F8); // chips, tracks
  static const navy = Color(0xFF0B3558); // headings, header bar (high contrast)
  static const ink = Color(0xFF1C2B39); // body text
  static const muted = Color(0xFF5B7083); // secondary text
  static const amber = Color(0xFFF59E0B); // call-to-action accent
  static const coral = Color(0xFFE4572E); // red-flag / urgent
  static const green = Color(0xFF1E9E6A); // normal / good
  static const card = Colors.white;
}

ThemeData buildTheme() {
  final base = ColorScheme.fromSeed(
    seedColor: AppColors.sky,
    primary: AppColors.sky,
    secondary: AppColors.amber,
    surface: AppColors.card,
    error: AppColors.coral,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: base,
    scaffoldBackgroundColor: AppColors.skyLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy),
      titleLarge: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy),
      titleMedium: TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy),
      bodyLarge: TextStyle(color: AppColors.ink, height: 1.4),
      bodyMedium: TextStyle(color: AppColors.ink, height: 1.4),
      bodySmall: TextStyle(color: AppColors.muted),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.skySoft),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: AppColors.navy,
        side: const BorderSide(color: AppColors.sky, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
