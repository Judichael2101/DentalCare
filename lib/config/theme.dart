// lib/config/theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // Couleurs de la palette chaude / romantique
  static const Color creamBackground = Color(0xFFFDFBF7);
  static const Color creamSurface = Color(0xFFFFF9F2);
  static const Color chocolateText = Color(0xFF3E2723);
  static const Color terracottaPrimary = Color(0xFFD32F2F);
  static const Color roseAccent = Color(0xFFF48FB1);
  
  // Couleurs d'état requises par l'application
  static const Color errorRed = Color(0xFFD32F2F);
  static const Color successGreen = Color(0xFF388E3C);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: creamBackground,
      colorScheme: const ColorScheme.light(
        primary: terracottaPrimary,
        secondary: roseAccent,
        surface: creamSurface,
        error: errorRed,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: chocolateText),
        headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: chocolateText),
        bodyLarge: TextStyle(fontSize: 16, color: chocolateText),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: creamSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: chocolateText),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: terracottaPrimary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}