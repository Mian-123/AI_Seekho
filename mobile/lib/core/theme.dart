import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppConstants.ink,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstants.primaryRed,
        brightness: Brightness.dark,
        surface: AppConstants.ink2,
        error: const Color(0xFFDC2626),
      ),
      textTheme: TextTheme(
        // Instrument Serif — display / headings
        displayLarge: GoogleFonts.instrumentSerif(
          color: AppConstants.textHi, fontSize: 30, height: 1.1, letterSpacing: -0.5,
        ),
        displayMedium: GoogleFonts.instrumentSerif(
          color: AppConstants.textHi, fontSize: 24, height: 1.1,
        ),
        headlineMedium: GoogleFonts.instrumentSerif(
          color: AppConstants.textHi, fontSize: 20, height: 1.2, letterSpacing: -0.3,
        ),
        headlineSmall: GoogleFonts.instrumentSerif(
          color: AppConstants.textHi, fontSize: 16, fontStyle: FontStyle.italic,
        ),

        // DM Sans — body
        bodyLarge: GoogleFonts.dmSans(
          color: AppConstants.textHi, fontSize: 13, fontWeight: FontWeight.w600,
        ),
        bodyMedium: GoogleFonts.dmSans(
          color: AppConstants.textMid, fontSize: 12, fontWeight: FontWeight.w400,
        ),
        bodySmall: GoogleFonts.dmSans(
          color: AppConstants.textLow, fontSize: 10, fontWeight: FontWeight.w400,
        ),

        // DM Mono — IDs, scores, data
        labelLarge: GoogleFonts.dmMono(
          color: AppConstants.textMid, fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 0.8,
        ),
        labelMedium: GoogleFonts.dmMono(
          color: AppConstants.textLow, fontSize: 9, fontWeight: FontWeight.w400,
        ),
        labelSmall: GoogleFonts.dmMono(
          color: AppConstants.textMute, fontSize: 8,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppConstants.ink2,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppConstants.line, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryRed,
          foregroundColor: AppConstants.textHi,
          elevation: 0,
          textStyle: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppConstants.textMid,
          side: const BorderSide(color: AppConstants.line),
          textStyle: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w500),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppConstants.lineSoft,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppConstants.ink,
        elevation: 0,
        titleTextStyle: GoogleFonts.dmSans(
          color: AppConstants.textHi, fontSize: 13, fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
