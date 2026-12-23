import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';
import 'portfolio_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var dark = true;
  try {
    final prefs = await SharedPreferences.getInstance();
    dark = prefs.getBool('darkTheme') ?? true;
  } catch (_) {
    dark = true;
  }
  runApp(PortfolioApp(initiallyDark: dark));
}

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key, this.initiallyDark = true});

  final bool initiallyDark;

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  late bool _dark = widget.initiallyDark;

  Future<void> _toggleTheme() async {
    setState(() => _dark = !_dark);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkTheme', _dark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loganathan A | Flutter and Java Developer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: PortfolioPage(
        dark: _dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
