import 'package:flutter/material.dart';

class FcArenaColors {
  static const Color navy = Color(0xFF070D1D);
  static const Color cardNavy = Color(0xFF101A33);
  static const Color gold = Color(0xFFE5B94C);
  static const Color textWhite = Color(0xFFF8FAFC);
  static const Color textMuted = Color(0xFF94A3B8);
}

ThemeData buildFcArenaTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: FcArenaColors.navy,
    colorScheme: const ColorScheme.dark(
      primary: FcArenaColors.gold,
      secondary: FcArenaColors.gold,
      surface: FcArenaColors.cardNavy,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: FcArenaColors.navy,
      foregroundColor: FcArenaColors.gold,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: FcArenaColors.cardNavy,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: FcArenaColors.gold.withValues(alpha: 0.25)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: FcArenaColors.gold,
        foregroundColor: FcArenaColors.navy,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
  );
}
