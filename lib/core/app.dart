import 'package:flutter/material.dart';
import '../features/home/home_page.dart';

class FluxorApp extends StatelessWidget {
  const FluxorApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Fluxor Plus', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B0D12),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8DAAFF), brightness: Brightness.dark,
        surface: const Color(0xFF141821)),
      fontFamily: 'Roboto', cardTheme: const CardThemeData(color: Color(0xFF141821), elevation: 0),
    ),
    home: const HomePage(),
  );
}
