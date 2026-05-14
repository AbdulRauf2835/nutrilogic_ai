import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static final TextTheme textTheme = GoogleFonts.dmSansTextTheme().copyWith(
    displayLarge: GoogleFonts.syne(fontSize: 36, fontWeight: FontWeight.w700),
    displayMedium: GoogleFonts.syne(fontSize: 32, fontWeight: FontWeight.w700),
    displaySmall: GoogleFonts.syne(fontSize: 28, fontWeight: FontWeight.w700),
    headlineLarge: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.w600),
    headlineMedium: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w600),
    headlineSmall: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w600),
    titleLarge: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w600),
    titleMedium: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600),
    titleSmall: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600),
    bodyLarge: GoogleFonts.dmSans(fontSize: 16),
    bodyMedium: GoogleFonts.dmSans(fontSize: 14),
    bodySmall: GoogleFonts.dmSans(fontSize: 12),
    labelLarge: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600),
    labelMedium: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600),
    labelSmall: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600),
  );

  static TextStyle numericLarge =
      GoogleFonts.orbitron(fontSize: 48, fontWeight: FontWeight.w700);
  static TextStyle numericMedium =
      GoogleFonts.orbitron(fontSize: 24, fontWeight: FontWeight.w600);
}
