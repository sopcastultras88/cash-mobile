import 'package:flutter/material.dart';

/// Две визуальные системы прототипа.
/// BS/2 — светлая, деловая, как в макетах вендора.
/// Alternative — тёмная, на Inter, бирюзово-индиговый акцент.
class AppThemes {
  static const Color bsPrimary = Color(0xFF1F5FA8);
  static const Color bsAccent = Color(0xFF00A39B);
  static const Color altPrimary = Color(0xFF2DD4BF);
  static const Color altAccent = Color(0xFF6366F1);
  static const Color altBg = Color(0xFF0B1114);
  static const Color altPanel = Color(0xFF141C21);

  static ThemeData bs() {
    final scheme = ColorScheme.fromSeed(
      seedColor: bsPrimary,
      brightness: Brightness.light,
    ).copyWith(
      primary: bsPrimary,
      secondary: bsAccent,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF3F6FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF12212E),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF6F8FB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD8E0EA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD8E0EA)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFE4EAF2), space: 1),
    );
  }

  static ThemeData alternative() {
    final scheme = ColorScheme.fromSeed(
      seedColor: altPrimary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: altPrimary,
      secondary: altAccent,
      surface: altPanel,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: altBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: altBg,
        foregroundColor: Color(0xFFE6EDF3),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: altPanel,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: Color(0xFF233039)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF10181D),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF233039)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF233039)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFF1C272E), space: 1),
    );
  }
}
