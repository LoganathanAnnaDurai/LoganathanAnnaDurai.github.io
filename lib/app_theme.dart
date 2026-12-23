import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF07090D);
  static const bgSoft = Color(0xFF0C1118);
  static const surface = Color(0xCC121821);
  static const surfaceSolid = Color(0xFF121821);
  static const line = Color(0xFF2A3340);
  static const text = Color(0xFFF4F1EA);
  static const muted = Color(0xFF9AA6B2);
  static const accent = Color(0xFF5EEAD4);
  static const accentDeep = Color(0xFF0F3D38);
  static const gold = Color(0xFFE8B86D);
}

class AppTheme {
  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.gold,
        surface: AppColors.surfaceSolid,
      ),
    );

    final outfit = GoogleFonts.outfitTextTheme(base.textTheme).apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    );

    return base.copyWith(
      textTheme: outfit.copyWith(
        displayLarge: GoogleFonts.syne(
          fontSize: 76,
          height: 0.94,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
        displayMedium: GoogleFonts.syne(
          fontSize: 48,
          height: 1.02,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
        headlineMedium: GoogleFonts.syne(
          fontSize: 34,
          height: 1.1,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
        titleLarge: GoogleFonts.syne(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
