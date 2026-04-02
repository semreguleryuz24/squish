import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Ana renkler — koyu tema (tek tema)
  static const background = Color(0xFF0A0A0A);
  static const surface = Color(0xFF151515);
  static const surfaceHigh = Color(0xFF1E1E1E);
  static const border = Color(0xFF2A2A2A);
  static const borderLight = Color(0xFF333333);

  // Metin
  static const textPrimary = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFF8A8A8A);
  static const textTertiary = Color(0xFF555555);

  // Accent renkler — her araç için ayrı
  static const accentOrange = Color(0xFFFF6B35);
  static const accentBlue = Color(0xFF4B9EFF);
  static const accentGreen = Color(0xFF3DD68C);
  static const accentYellow = Color(0xFFFFD60A);
  static const accentPurple = Color(0xFFB07BFF);

  // Gradient'lar
  static const gradientOrange = [Color(0xFFFF6B35), Color(0xFFFF3B00)];
  static const gradientBlue = [Color(0xFF4B9EFF), Color(0xFF0066FF)];
  static const gradientGreen = [Color(0xFF3DD68C), Color(0xFF00B347)];
  static const gradientYellow = [Color(0xFFFFD60A), Color(0xFFFF9500)];

  // Shimmer için
  static const shimmerBase = Color(0xFF1A1A1A);
  static const shimmerHighlight = Color(0xFF2A2A2A);

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
    ),
    colorScheme: const ColorScheme.dark(
      primary: accentOrange,
      surface: surface,
      onPrimary: Colors.white,
      onSurface: textPrimary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: const IconThemeData(color: textPrimary),
      titleTextStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: border, width: 0.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accentOrange,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: textPrimary,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: const BorderSide(color: border, width: 1),
        textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surface,
      selectedItemColor: accentOrange,
      unselectedItemColor: textTertiary,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    dividerTheme: const DividerThemeData(
      color: border,
      thickness: 0.5,
    ),
  );
}
