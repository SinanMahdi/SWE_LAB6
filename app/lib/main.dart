import 'package:flutter/material.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/core/config.dart';
import 'package:healthfinder/screens/start_screen.dart';

void main() {
  runApp(AppScope(
    services: AppServices.live(AppConfig.apiBaseUrl),
    child: const HealthFinderApp(),
  ));
}

class HealthFinderApp extends StatelessWidget {
  const HealthFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HealthFinder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3), // Medical Blue
          onPrimary: Colors.white,
          secondary: const Color(0xFF4DB6AC), // Soft Teal
          error: const Color(0xFFE53935), // Red for alerts
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2196F3),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2196F3),
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontSize: 16),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        useMaterial3: true,
      ),
      home: const StartScreen(),
    );
  }
}
