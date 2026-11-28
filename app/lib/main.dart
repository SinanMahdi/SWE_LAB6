import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/core/config.dart';
import 'package:healthfinder/screens/login_screen.dart';
import 'package:healthfinder/screens/start_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    // Build the accessibility tree on the web: screen readers can read the
    // canvas-drawn UI, and Selenium can find and click real DOM elements.
    SemanticsBinding.instance.ensureSemantics();
  }
  final services = AppServices.live(AppConfig.apiBaseUrl);
  await services.session.restore();
  runApp(AppScope(services: services, child: const HealthFinderApp()));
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
      home: const AuthGate(),
    );
  }
}

/// Shows the login screen until the user logs in or chooses guest mode.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AppScope.of(context).session;
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => session.isLoggedIn || session.isGuest
          ? const StartScreen()
          : const LoginScreen(),
    );
  }
}
