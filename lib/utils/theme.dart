import 'package:flutter/material.dart';

class AppTheme {
  // Primary palette
  static const Color primaryRed = Color(0xFFCC0000);
  static const Color darkRed = Color(0xFF8B0000);
  static const Color crimson = Color(0xFFDC143C);

  // Severity colors matching Zabbix
  static const Color disaster = Color(0xFF960000);
  static const Color disasterBg = Color(0xFFCC3333);
  static const Color high = Color(0xFFD96000);
  static const Color highBg = Color(0xFFE07840);
  static const Color average = Color(0xFFD08000);
  static const Color averageBg = Color(0xFFE0A030);
  static const Color warning = Color(0xFF808000);
  static const Color info = Color(0xFF0080FF);

  // Status colors
  static const Color problemRed = Color(0xFFCC0000);
  static const Color resolvedGreen = Color(0xFF2E7D32);

  // Surface colors
  static const Color background = Color(0xFF0F0F12);
  static const Color surface = Color(0xFF16161A);
  static const Color surfaceVariant = Color(0xFF1E1E24);
  static const Color cardBg = Color(0xFF1A1A20);
  static const Color headerBg = Color(0xFF111115);
  static const Color rowEven = Color(0xFF16161A);
  static const Color rowOdd = Color(0xFF1C1C22);
  static const Color divider = Color(0xFF2A2A35);

  // Text colors
  static const Color textPrimary = Color(0xFFE8E8EE);
  static const Color textSecondary = Color(0xFF9090A0);
  static const Color textMuted = Color(0xFF606070);
  static const Color textAccent = Color(0xFFFF4444);

  // Border
  static const Color border = Color(0xFF2D2D3A);
  

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primaryRed,
        secondary: crimson,
        surface: surface,
        error: disasterBg,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: headerBg,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      dividerTheme: const DividerThemeData(
        color: divider,
        thickness: 1,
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
        thumbColor: MaterialStatePropertyAll(Colors.transparent),
        trackColor: MaterialStatePropertyAll(Colors.transparent),
        trackBorderColor: MaterialStatePropertyAll(Colors.transparent),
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