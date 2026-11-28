import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/core/session.dart';
import 'package:healthfinder/main.dart';
import 'package:healthfinder/repositories/auth_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';

void main() {
  late MockAuthRepository auth;

  setUp(() => auth = MockAuthRepository());

  Future<void> pumpApp(WidgetTester tester) async {
    final services = AppServices(
      doctors: MockDoctorRepository(),
      hospitals: MockHospitalRepository(),
      session: SessionController(auth, MemorySessionStore()),
    );
    await tester.pumpWidget(AppScope(services: services, child: const HealthFinderApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('a logged-out user starts on the login screen', (tester) async {
    await pumpApp(tester);

    expect(find.text('Log in to HealthFinder'), findsOneWidget);
  });

  testWidgets('invalid phone is reported and the API is not called', (tester) async {
    await pumpApp(tester);

    await tester.enterText(find.widgetWithText(TextFormField, 'Phone number'), '12345');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'demo1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.textContaining('11-digit mobile number'), findsOneWidget);
    verifyNever(() => auth.login(any(), any()));
  });

  testWidgets('correct login opens the home screen with a greeting', (tester) async {
    when(() => auth.login('01712345678', 'demo1234')).thenAnswer(
        (_) async => const AuthSession(token: 't', user: demoUser));
    await pumpApp(tester);

    await tester.enterText(find.widgetWithText(TextFormField, 'Phone number'), '01712345678');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'demo1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to HealthFinder'), findsOneWidget);
    expect(find.text('Hello, Demo Patient'), findsOneWidget);
  });

  testWidgets('server rejection is shown to the user', (tester) async {
    when(() => auth.login(any(), any())).thenThrow(
        ApiException(401, 'UNAUTHORIZED', 'Wrong phone number or password.'));
    await pumpApp(tester);

    await tester.enterText(find.widgetWithText(TextFormField, 'Phone number'), '01712345678');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'wrong123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Wrong phone number or password.'), findsOneWidget);
  });

  testWidgets('guests can still browse the directory', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(find.text('Look for Doctor'), findsOneWidget);
  });
}
