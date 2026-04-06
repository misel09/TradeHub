// lib/utils/app_theme.dart
// TradeHub design system — Navy, Maroon, and Cream palette

import 'package:flutter/material.dart';

class AppTheme {
  // ─── Brand Colors (From Mockup) ────────────────────────────────────────────────
  static const Color navy = Color(0xFF111827);       // Primary Navy
  static const Color maroon = Color(0xFF7C162E);     // Accent Maroon
  static const Color cream = Color(0xFFF9F6EE);      // Elegant Cream Background
  static const Color softGrey = Color(0xFFF1F1F1);   // Input/Card Surface
  static const Color error = Color(0xFFE11D48);      // Red for errors
  static const Color textMain = Color(0xFF111827);    // Dark text
  static const Color textSub = Color(0xFF6B7280);    // Grey text

  // Aliases for compatibility with existing widgets
  static const Color primary = navy;
  static const Color success = Colors.green;
  static const Color warning = Colors.orange;

  // ─── Shared Theme ─────────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: navy,
        secondary: maroon,
        surface: cream,
        background: cream,
        error: error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textMain,
      ),
      scaffoldBackgroundColor: cream,
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: textMain,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textMain,
          letterSpacing: 0.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: softGrey,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: navy, width: 1.5),
        ),
        labelStyle: const TextStyle(color: textSub, fontFamily: 'Poppins'),
        hintStyle: const TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFEEEEEE), width: 1),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: navy,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),
    );
  }

  // Dark theme follows the same high-contrast navy logic
  static ThemeData get darkTheme => lightTheme.copyWith(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0F172A),
    colorScheme: const ColorScheme.dark(
      primary: navy,
      secondary: maroon,
      surface: Color(0xFF1E293B),
      background: Color(0xFF0F172A),
    ),
  );
}
