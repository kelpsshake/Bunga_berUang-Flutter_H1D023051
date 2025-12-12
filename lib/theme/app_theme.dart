import 'package:flutter/material.dart';


class AppTheme {
  static const Color primary = Color(0xFF5D4037);
  static const Color primaryLight = Color(0xFF8D6E63);
  static const Color cream = Color(0xFFEFEBE9);
  static const Color brownLight = Color(0xFFD7CCC8);

  static final ThemeData lightTheme = ThemeData(
      brightness: Brightness.light,
      primaryColor: primary,
      scaffoldBackgroundColor: cream,
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0, 
      ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      ),
      colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: primaryLight,
      brightness: Brightness.light,
    ),
  );
}