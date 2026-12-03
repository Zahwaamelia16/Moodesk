
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/moodesk_widgets.dart';

class MoodeskTheme {
  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    fontFamily: GoogleFonts.poppins().fontFamily,
    useMaterial3: true,

    scaffoldBackgroundColor: const Color(0xFF111827),

    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: AppColors.primary,
      primary: const Color(0xFF6D91FF),
      secondary: const Color(0xFF9BAAFF),
      surface: const Color(0xFF1F2937),
    ),

    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Color(0xFF0F1729),
      contentTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      actionTextColor: Colors.white,
      behavior: SnackBarBehavior.floating,
      elevation: 6,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF111827),
      foregroundColor: Color(0xFFF3F4F6),
      elevation: 0,
      centerTitle: false,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1F2937),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Color(0xFF374151),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Color(0xFF374151),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Color(0xFF6D91FF),
          width: 1.5,
        ),
      ),
    ),

    textTheme: GoogleFonts.poppinsTextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: const Color(0xFFF3F4F6),
      displayColor: const Color(0xFFF3F4F6),
    ),

    dividerColor: const Color(0xFF374151),
  );
}
