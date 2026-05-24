import 'package:flutter/material.dart';
import 'home_page.dart';

void main() {
  runApp(const CanyonWeatherApp());
}

class CanyonWeatherApp extends StatelessWidget {
  const CanyonWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Canyon Weather',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB55A32),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7EFE7),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: const HomePage(),
    );
  }
}
