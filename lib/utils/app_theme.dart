import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Color Palette — deep navy + electric amber (law enforcement + tech)
  static const Color primary = Color(0xFF0A1628);       // deep navy
  static const Color accent = Color(0xFFFFB300);        // electric amber
  static const Color accentDark = Color(0xFFE65100);    // burnt orange
  static const Color surface = Color(0xFF122040);       // card surface
  static const Color surfaceLight = Color(0xFF1C3057);  // lighter surface
  static const Color danger = Color(0xFFEF5350);
  static const Color success = Color(0xFF26A69A);
  static const Color warning = Color(0xFFFFCA28);
  static const Color textPrimary = Color(0xFFF0F4FF);
  static const Color textSecondary = Color(0xFF8BA3C7);

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: primary,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      secondary: accentDark,
      surface: surface,
      error: danger,
    ),
    textTheme: GoogleFonts.rajdhaniTextTheme().copyWith(
      displayLarge: GoogleFonts.rajdhani(color: textPrimary, fontWeight: FontWeight.w700, fontSize: 32),
      displayMedium: GoogleFonts.rajdhani(color: textPrimary, fontWeight: FontWeight.w700, fontSize: 26),
      titleLarge: GoogleFonts.rajdhani(color: textPrimary, fontWeight: FontWeight.w600, fontSize: 20),
      titleMedium: GoogleFonts.rajdhani(color: textPrimary, fontWeight: FontWeight.w600, fontSize: 17),
      bodyLarge: GoogleFonts.inter(color: textPrimary, fontSize: 15),
      bodyMedium: GoogleFonts.inter(color: textSecondary, fontSize: 13),
      labelLarge: GoogleFonts.rajdhani(color: primary, fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: 1.2),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: primary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.rajdhani(color: textPrimary, fontWeight: FontWeight.w700, fontSize: 22),
      iconTheme: const IconThemeData(color: textPrimary),
    ),
    cardTheme: const CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: GoogleFonts.rajdhani(fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: 1),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surface,
      selectedItemColor: accent,
      unselectedItemColor: Color(0xFF4A6080),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceLight,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF1C3057))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: accent, width: 1.5)),
      labelStyle: GoogleFonts.inter(color: Color(0xFF8BA3C7)),
      hintStyle: GoogleFonts.inter(color: Color(0xFF4A6080)),
    ),
    dividerColor: const Color(0xFF1C3057),
    iconTheme: const IconThemeData(color: textSecondary),
  );
}
