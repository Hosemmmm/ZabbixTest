import 'package:flutter/material.dart';

class AppTheme {
  // Primary palette - Soft & Professional
  static const Color primaryRed = Color(0xFFD84444);
  static const Color darkRed = Color(0xFFC63636);
  static const Color crimson = Color(0xFFE85555);

  // Severity colors - Visible & Professional
  static const Color disaster = Color(0xFFD94747);
  static const Color disasterBg = Color(0xFFE85555);
  static const Color high = Color(0xFFEA8B6B);
  static const Color highBg = Color(0xFFE87865);
  static const Color average = Color(0xFFF0A030);
  static const Color averageBg = Color(0xFFE8A535);
  static const Color warning = Color(0xFFF0B030);
  static const Color info = Color(0xFF4A9EFF);

  // Status colors
  static const Color problemRed = Color(0xFFD84444);
  static const Color resolvedGreen = Color(0xFF4CAF50);

  // Surface colors - Light & Clean
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F7);
  static const Color cardBg = Color(0xFFFFFBFA);
  static const Color headerBg = Color(0xFFFFFFFF);
  static const Color rowEven = Color(0xFFFAFAFA);
  static const Color rowOdd = Color(0xFFFFFBFA);
  static const Color divider = Color(0xFFE8E8EB);

  // Text colors
  static const Color textPrimary = Color(0xFF1F1F1F);
  static const Color textSecondary = Color(0xFF737373);
  static const Color textMuted = Color(0xFFA0A0A0);
  static const Color textAccent = Color(0xFFD84444);

  // Border
  static const Color border = Color(0xFFE0E0E3);
  

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: primaryRed,
        secondary: crimson,
        surface: surface,
        error: disasterBg,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: headerBg,
        foregroundColor: textPrimary,
        elevation: 1,
        shadowColor: Color.fromARGB(20, 0, 0, 0),
        centerTitle: false,
      ),
      dividerTheme: const DividerThemeData(
        color: divider,
        thickness: 0.8,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryRed, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      scrollbarTheme: const ScrollbarThemeData(
        thumbColor: MaterialStatePropertyAll(Color(0xFFD0D0D5)),
        trackColor: MaterialStatePropertyAll(Color(0xFFF5F5F5)),
      ),
    );
  }

  static Color severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'disaster':
        return disasterBg;
      case 'high':
        return highBg;
      case 'average':
        return averageBg;
      case 'warning':
        return warning;
      case 'information':
        return info;
      default:
        return textMuted;
    }
  }

  static Color severityTextColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'disaster':
        return Colors.white;
      case 'high':
        return Colors.white;
      case 'average':
        return Colors.white;
      default:
        return Colors.white;
    }
  }
}