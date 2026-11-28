import 'package:flutter/material.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/screens/doctor_search_screen.dart';
import 'package:healthfinder/screens/hospital_search_screen.dart';
import 'package:healthfinder/screens/my_appointments_screen.dart';
import 'package:healthfinder/screens/notifications_screen.dart';

/// One button on the home menu. New modules add an entry to [_menu].
class _MenuEntry {
  const _MenuEntry(this.label, this.icon, this.builder, {this.requiresLogin = false});

  final String label;
  final IconData icon;
  final WidgetBuilder builder;
  final bool requiresLogin;
}

final List<_MenuEntry> _menu = [
  _MenuEntry('Look for Doctor', Icons.person_search, (_) => const DoctorSearchScreen()),
  _MenuEntry('Look for Hospital', Icons.local_hospital_outlined,
      (_) => const HospitalSearchScreen()),
  _MenuEntry('My Appointments', Icons.event_note, (_) => const MyAppointmentsScreen(),
      requiresLogin: true),
  _MenuEntry('Notifications', Icons.notifications, (_) => const NotificationsScreen(),
      requiresLogin: true),
];

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  void _open(BuildContext context, _MenuEntry entry) {
    if (entry.requiresLogin && !AppScope.of(context).session.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to use this feature.')),
      );
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: entry.builder));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = AppScope.of(context).session;
    final user = session.user;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(24),
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      ),
                      child: Icon(
                        Icons.local_hospital_rounded,
                        size: 60,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Welcome to HealthFinder',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF263238),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user == null ? 'Your guide to doctors and hospitals.' : 'Hello, ${user.name}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.4),
                    ),
                    const SizedBox(height: 30),
                    for (final entry in _menu) ...[
                      ElevatedButton.icon(
                        onPressed: () => _open(context, entry),
                        icon: Icon(entry.icon),
                        label: Text(entry.label),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          elevation: 4,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextButton.icon(
                      onPressed: session.logout,
                      icon: Icon(session.isLoggedIn ? Icons.logout : Icons.login),
                      label: Text(session.isLoggedIn ? 'Log out' : 'Log in'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
