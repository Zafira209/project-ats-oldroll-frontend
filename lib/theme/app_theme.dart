import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Warna utama Oldroll
  static const Color forestGreen = Color(0xFF203D30);
  static const Color sageGreen = Color(0xFF849078);
  static const Color cream = Color(0xFFF5EBDD);
  static const Color beige = Color(0xFFD9B98C);
  static const Color darkText = Color(0xFF292820);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    scaffoldBackgroundColor: cream,

    colorScheme: ColorScheme.fromSeed(
      seedColor: forestGreen,
      primary: forestGreen,
      secondary: sageGreen,
      surface: cream,
    ),

    // Font utama
    textTheme: GoogleFonts.nunitoSansTextTheme().apply(
      bodyColor: darkText,
      displayColor: darkText,
    ),

    // AppBar
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: forestGreen,
      elevation: 0,
      centerTitle: true,
    ),

    // Input seperti email dan password
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE5D8C5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: forestGreen,
          width: 1.5,
        ),
      ),
    ),

    // Tombol utama
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: forestGreen,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: GoogleFonts.nunitoSans(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}
