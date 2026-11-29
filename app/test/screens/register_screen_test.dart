import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/core/session.dart';
import 'package:healthfinder/repositories/auth_repository.dart';
import 'package:healthfinder/screens/register_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';

void main() {
  test('ApiAuthRepository trims input and parses the session', () async {
    final bodies = <String, Map<String, dynamic>>{};
    final repo = ApiAuthRepository(ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/logout')) return http.Response('', 204);
        bodies[request.url.path] = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
            jsonEncode({
              'data': {'token': 'tok', 'user': {'id': 1, 'name': 'Demo Patient', 'phone': '01712345678'}}
            }),
            200);
      }),
    ));

    final s1 = await repo.register(' Demo Patient ', ' 01712345678 ', 'demo1234');
    await repo.login('01712345678 ', 'demo1234');
    await repo.logout();

    expect(s1.token, 'tok');
    expect(s1.user.toJson(), {'id': 1, 'name': 'Demo Patient', 'phone': '01712345678'});
    expect(bodies['/api/auth/register'], {'name': 'Demo Patient', 'phone': '01712345678', 'password': 'demo1234'});
    expect(bodies['/api/auth/login']!['phone'], '01712345678');
  });

  group('RegisterScreen', () {
    late MockAuthRepository auth;
    setUp(() => auth = MockAuthRepository());

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(AppScope(
        services: testServices(session: SessionController(auth, MemorySessionStore())),
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> fill(WidgetTester tester, String name, String phone, String password) async {
      await tester.enterText(find.widgetWithText(TextFormField, 'Full name'), name);
      await tester.enterText(find.widgetWithText(TextFormField, 'Phone number'), phone);
      await tester.enterText(find.widgetWithText(TextFormField, 'Password'), password);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.pumpAndSettle();
    }

    testWidgets('client-side rules stop a weak password', (tester) async {
      await pump(tester);
      await fill(tester, 'Demo Patient', '01712345678', 'short');

      expect(find.text('Use at least 8 characters with letters and digits.'), findsOneWidget);
      verifyNever(() => auth.register(any(), any(), any()));
    });

    testWidgets('a taken phone number is reported by the server', (tester) async {
      when(() => auth.register(any(), any(), any())).thenThrow(ApiException(
          409, 'PHONE_TAKEN', 'An account with this phone number already exists.'));
      await pump(tester);
      await fill(tester, 'Demo Patient', '01712345678', 'demo1234');

      expect(find.text('An account with this phone number already exists.'), findsOneWidget);
    });

    testWidgets('success closes the screen', (tester) async {
      when(() => auth.register('Demo Patient', '01712345678', 'demo1234'))
          .thenAnswer((_) async => const AuthSession(token: 't', user: demoUser));
      await pump(tester);
      await fill(tester, 'Demo Patient', '01712345678', 'demo1234');

      expect(find.text('Create an account'), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });
  });
}
