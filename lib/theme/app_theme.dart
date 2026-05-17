// lib/theme/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  // Bella Ciao Brand Colors
  static const Color primaryRed = Color(0xFFD32F2F);
  static const Color darkRed = Color(0xFF9A0007);
  static const Color lightRed = Color(0xFFFF6659);
  static const Color cream = Color(0xFFFFF8E1);
  static const Color warmWhite = Color(0xFFFFFBF5);
  static const Color charcoal = Color(0xFF2C2C2C);
  static const Color softGrey = Color(0xFFF5F5F5);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textGrey = Color(0xFF757575);

  // List Type Colors
  static const Color rbColor = Color(0xFFD32F2F); // Red for Restaurant Bazar
  static const Color sbColor = Color(0xFF1565C0); // Blue for Stuff Bazar

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryRed,
        primary: primaryRed,
        secondary: darkRed,
        surface: warmWhite,
        background: warmWhite,
      ),
      scaffoldBackgroundColor: warmWhite,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      fontFamily: 'Lato',
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryRed,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      chipTheme: ChipThemeData(
        selectedColor: primaryRed,
        labelStyle: const TextStyle(fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: softGrey,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
