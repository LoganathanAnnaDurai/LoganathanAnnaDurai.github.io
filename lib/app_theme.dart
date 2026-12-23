import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.bg,
    required this.surface,
    required this.nav,
    required this.overlay,
    required this.line,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentSoft,
    required this.gold,
    required this.goldSoft,
    required this.pill,
    required this.onAccent,
    required this.grid,
    required this.orbTeal,
    required this.orbGold,
  });

  final Color bg;
  final Color surface;
  final Color nav;
  final Color overlay;
  final Color line;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentSoft;
  final Color gold;
  final Color goldSoft;
  final Color pill;
  final Color onAccent;
  final Color grid;
  final Color orbTeal;
  final Color orbGold;

  static const dark = Palette(
    bg: Color(0xFF07090D),
    surface: Color(0xCC121821),
    nav: Color(0xB307090D),
    overlay: Color(0xCC07090D),
    line: Color(0x332A3340),
    text: Color(0xFFF4F1EA),
    muted: Color(0xFF9AA6B2),
    accent: Color(0xFF5EEAD4),
    accentSoft: Color(0x1A5EEAD4),
    gold: Color(0xFFE8B86D),
    goldSoft: Color(0x1AE8B86D),
    pill: Color(0xFF0C121A),
    onAccent: Color(0xFF06221C),
    grid: Color(0x14FFFFFF),
    orbTeal: Color(0x335EEAD4),
    orbGold: Color(0x2EE8B86D),
  );

  static const light = Palette(
    bg: Color(0xFFF4F0E8),
    surface: Color(0xE6FFFFFF),
    nav: Color(0xD9F4F0E8),
    overlay: Color(0xCCF4F0E8),
    line: Color(0x332A3340),
    text: Color(0xFF161B22),
    muted: Color(0xFF5C6770),
    accent: Color(0xFF0E8A7D),
    accentSoft: Color(0x1A0E8A7D),
    gold: Color(0xFF9A6B1F),
    goldSoft: Color(0x1A9A6B1F),
    pill: Color(0xFFF7F3EC),
    onAccent: Color(0xFFF7FFFD),
    grid: Color(0x14000000),
    orbTeal: Color(0x330E8A7D),
    orbGold: Color(0x2E9A6B1F),
  );

  static Palette of(BuildContext context) {
    return Theme.of(context).extension<Palette>() ?? dark;
  }

  @override
  Palette copyWith({
    Color? bg,
    Color? surface,
    Color? nav,
    Color? overlay,
    Color? line,
    Color? text,
    Color? muted,
    Color? accent,
    Color? accentSoft,
    Color? gold,
    Color? goldSoft,
    Color? pill,
    Color? onAccent,
    Color? grid,
    Color? orbTeal,
    Color? orbGold,
  }) {
    return Palette(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      nav: nav ?? this.nav,
      overlay: overlay ?? this.overlay,
      line: line ?? this.line,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      gold: gold ?? this.gold,
      goldSoft: goldSoft ?? this.goldSoft,
      pill: pill ?? this.pill,
      onAccent: onAccent ?? this.onAccent,
      grid: grid ?? this.grid,
      orbTeal: orbTeal ?? this.orbTeal,
      orbGold: orbGold ?? this.orbGold,
    );
  }

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) return this;
    return Palette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      nav: Color.lerp(nav, other.nav, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      line: Color.lerp(line, other.line, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldSoft: Color.lerp(goldSoft, other.goldSoft, t)!,
      pill: Color.lerp(pill, other.pill, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      grid: Color.lerp(grid, other.grid, t)!,
      orbTeal: Color.lerp(orbTeal, other.orbTeal, t)!,
      orbGold: Color.lerp(orbGold, other.orbGold, t)!,
    );
  }
}

class AppTheme {
  static ThemeData dark() => _build(Brightness.dark, Palette.dark);

  static ThemeData light() => _build(Brightness.light, Palette.light);

  static ThemeData _build(Brightness brightness, Palette palette) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.bg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: palette.accent,
        onPrimary: palette.onAccent,
        secondary: palette.gold,
        onSecondary: palette.text,
        error: const Color(0xFFB42318),
        onError: Colors.white,
        surface: palette.bg,
        onSurface: palette.text,
      ),
    );

    final outfit = GoogleFonts.outfitTextTheme(base.textTheme).apply(
      bodyColor: palette.text,
      displayColor: palette.text,
    );

    return base.copyWith(
      extensions: [palette],
      textTheme: outfit.copyWith(
        displayLarge: GoogleFonts.syne(
          fontSize: 48,
          height: 1.05,
          fontWeight: FontWeight.w800,
          color: palette.text,
        ),
        displayMedium: GoogleFonts.syne(
          fontSize: 32,
          height: 1.12,
          fontWeight: FontWeight.w800,
          color: palette.text,
        ),
        headlineMedium: GoogleFonts.syne(
          fontSize: 26,
          height: 1.2,
          fontWeight: FontWeight.w800,
          color: palette.text,
        ),
        titleLarge: GoogleFonts.syne(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: palette.text,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 15,
          height: 1.6,
          color: palette.muted,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 14,
          height: 1.55,
          color: palette.text,
        ),
      ),
      iconTheme: IconThemeData(color: palette.text),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
