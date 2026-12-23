import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'portfolio_page.dart';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loganathan A | Flutter and Java Developer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const PortfolioPage(),
    );
  }
}
