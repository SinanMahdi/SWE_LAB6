import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/session.dart';
import 'package:healthfinder/repositories/auth_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';

void main() {
  late MockAuthRepository auth;
  late MemorySessionStore store;
  late SessionController session;

  setUp(() {
    auth = MockAuthRepository();
    store = MemorySessionStore();
    session = SessionController(auth, store);
  });

  test('login keeps the token in memory and in the store', () async {
    when(() => auth.login('01712345678', 'demo1234')).thenAnswer(
        (_) async => const AuthSession(token: 't-1', user: demoUser));

    await session.login('01712345678', 'demo1234');

    expect(session.isLoggedIn, isTrue);
    expect(session.token, 't-1');
    expect(store.saved?.token, 't-1');
    expect(store.saved?.user.name, 'Demo Patient');
  });

  test('restore brings back a saved session after an app restart', () async {
    store.saved = const StoredSession(token: 't-2', user: demoUser);

    await session.restore();

    expect(session.user?.phone, '01712345678');
  });

  test('failed login leaves the user logged out and rethrows', () async {
    when(() => auth.login(any(), any())).thenThrow(
        ApiException(401, 'UNAUTHORIZED', 'Wrong phone number or password.'));

    await expectLater(session.login('01712345678', 'bad'), throwsA(isA<ApiException>()));
    expect(session.isLoggedIn, isFalse);
    expect(store.saved, isNull);
  });

  test('logout clears local state even if the server call fails', () async {
    store.saved = const StoredSession(token: 't-3', user: demoUser);
    await session.restore();
    when(() => auth.logout()).thenThrow(ApiException(0, 'NETWORK', 'offline'));

    await session.logout();

    expect(session.isLoggedIn, isFalse);
    expect(store.saved, isNull);
  });

  test('listeners are notified when the session changes', () async {
    when(() => auth.register('Demo Patient', '01712345678', 'demo1234')).thenAnswer(
        (_) async => const AuthSession(token: 't-4', user: demoUser));
    var notified = 0;
    session.addListener(() => notified++);

    await session.register('Demo Patient', '01712345678', 'demo1234');

    expect(notified, 1);
  });
}
