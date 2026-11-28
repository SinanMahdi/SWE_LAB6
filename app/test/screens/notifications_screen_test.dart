import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/app_notification.dart';
import 'package:healthfinder/screens/notifications_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';

void main() {
  test('AppNotification.fromJson reads the read flag', () {
    final n = AppNotification.fromJson({
      'id': 4,
      'title': 'Serial 3 booked',
      'body': 'Dr. Jamal Uddin on 2026-12-05.',
      'read': false,
      'createdAt': '2026-12-01 10:00:00',
    });

    expect(n.read, isFalse);
    expect(n.title, 'Serial 3 booked');
  });

  testWidgets('lists notifications and marks one read when tapped', (tester) async {
    final repo = MockNotificationRepository();
    when(() => repo.mine()).thenAnswer((_) async => [
          const AppNotification(id: 4, title: 'Serial 3 booked', body: 'Dr. Jamal Uddin', read: false),
          const AppNotification(id: 2, title: 'Serial 1 cancelled', body: 'Old one', read: true),
        ]);
    when(() => repo.markRead(4)).thenAnswer((_) async {});

    await tester.pumpWidget(AppScope(
      services: testServices(notifications: repo),
      child: const MaterialApp(home: NotificationsScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Serial 3 booked'), findsOneWidget);
    expect(find.text('Serial 1 cancelled'), findsOneWidget);

    await tester.tap(find.text('Serial 3 booked'));
    await tester.pumpAndSettle();

    verify(() => repo.markRead(4)).called(1);
    verifyNever(() => repo.markRead(2));
  });
}
