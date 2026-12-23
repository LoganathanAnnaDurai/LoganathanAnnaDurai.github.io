import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'portfolio_page.dart';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF071018),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF3EE0C5),
        secondary: Color(0xFFF2B84B),
        surface: Color(0xFF101C28),
      ),
    );

    return MaterialApp(
      title: 'Loganathan A | Flutter and Java Developer',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
          bodyColor: const Color(0xFFE7EEF5),
          displayColor: Colors.white,
        ),
      ),
      home: const PortfolioPage(),
    );
  }
}
