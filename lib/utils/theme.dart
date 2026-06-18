import 'package:flutter/material.dart';

class MirrorTheme {
  // Calming Premium Color Palette
  static const Color calmTeal = Color(0xFF8ED1C6);
  static const Color softLavender = Color(0xFFD3C5E5);
  static const Color deepSlate = Color(0xFF1E262F);
  static const Color pureWhite = Color(0xFFFFFFFF);
  
  // Stress-related Warning Palettes
  static const Color alertOrange = Color(0xFFFF9E7D);
  static const Color alertRed = Color(0xFFE96B6B);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: calmTeal,
      scaffoldBackgroundColor: const Color(0xFFF6F8FA),
      cardColor: pureWhite,
      colorScheme: const ColorScheme.light(
        primary: calmTeal,
        secondary: softLavender,
        surface: pureWhite,
        error: alertRed,
      ),
      fontFamily: 'Inter',
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: deepSlate),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: deepSlate),
        bodyLarge: TextStyle(fontSize: 16, color: deepSlate),
        bodyMedium: TextStyle(fontSize: 14, color: Colors.black54),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: calmTeal,
      scaffoldBackgroundColor: const Color(0xFF12161A),
      cardColor: const Color(0xFF1E262F),
      colorScheme: const ColorScheme.dark(
        primary: calmTeal,
        secondary: softLavender,
        surface: Color(0xFF1E262F),
        error: alertRed,
      ),
      fontFamily: 'Inter',
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: pureWhite),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: pureWhite),
        bodyLarge: TextStyle(fontSize: 16, color: pureWhite),
        bodyMedium: TextStyle(fontSize: 14, color: Colors.white70),
      ),
    );
  }

  static BoxDecoration calmGradient(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      gradient: LinearGradient(
        colors: isDark 
          ? [const Color(0xFF141E28), const Color(0xFF261C30)]
          : [calmTeal.withOpacity(0.2), softLavender.withOpacity(0.2)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }

  static BoxDecoration stressGradient() {
    return const BoxDecoration(
      gradient: LinearGradient(
        colors: [alertOrange, alertRed],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }
}