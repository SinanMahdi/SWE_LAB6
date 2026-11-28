import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/core/session.dart';
import 'package:healthfinder/main.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('a returning user lands on the home menu', (tester) async {
    final store = MemorySessionStore()
      ..saved = const StoredSession(token: 't', user: demoUser);
    final session = SessionController(MockAuthRepository(), store);
    await session.restore();

    await tester.pumpWidget(AppScope(
      services: AppServices(
        doctors: MockDoctorRepository(),
        hospitals: MockHospitalRepository(),
        session: session,
      ),
      child: const HealthFinderApp(),
    ));

    expect(find.text('Welcome to HealthFinder'), findsOneWidget);
    expect(find.text('Look for Doctor'), findsOneWidget);
    expect(find.text('Look for Hospital'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });
}
