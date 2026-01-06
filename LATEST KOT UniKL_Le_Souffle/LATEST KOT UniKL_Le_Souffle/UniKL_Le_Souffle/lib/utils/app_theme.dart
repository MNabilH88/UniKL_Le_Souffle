import 'package:flutter/material.dart';

class AppTheme {
  // Client Theme Colors (Orange/Warm)
  static const Color clientPrimary = Color(0xFFE67E22); // Pumpkin Orange
  static const Color clientSecondary = Color(0xFFD35400); // Darker Orange
  static const Color clientBackground = Color(0xFFFDF6EC); // Very light orange/cream
  static const Color clientSurface = Colors.white;
  static const Color clientText = Color(0xFF2C3E50);

  // Admin Theme Colors (Purple/Vibrant)
  static const Color adminPrimary = Color(0xFF9B59B6); // Amethyst Purple
  static const Color adminSecondary = Color(0xFF8E44AD); // Wisteria Purple
  static const Color adminBackground = Color(0xFFF4ECF7); // Very light purple
  static const Color adminSurface = Colors.white;
  static const Color adminText = Color(0xFF2C3E50);

  static ThemeData getClientTheme() {
    return ThemeData(
      primaryColor: clientPrimary,
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: clientPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      colorScheme: ColorScheme.fromSwatch().copyWith(
        primary: clientPrimary,
        secondary: clientSecondary,
        surface: clientSurface,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: clientPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF3F4F6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: clientPrimary, width: 2),
        ),
      ),
    );
  }

  static ThemeData getAdminTheme() {
    return ThemeData(
      primaryColor: adminPrimary,
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: adminPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      colorScheme: ColorScheme.fromSwatch().copyWith(
        primary: adminPrimary,
        secondary: adminSecondary,
        surface: adminSurface,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: adminPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: adminPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: adminPrimary, width: 2),
        ),
      ),
    );
  }
}
