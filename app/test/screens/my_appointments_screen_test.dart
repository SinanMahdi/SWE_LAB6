import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/appointment.dart';
import 'package:healthfinder/screens/my_appointments_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../models/appointment_model_test.dart' show appointmentJson;
import '../support/fakes.dart';

void main() {
  // A future date so the serial can still be cancelled.
  final future = DateTime.now().add(const Duration(days: 5));
  final upcoming = Appointment.fromJson({...appointmentJson, 'date': isoDate(future)});
  final cancelled = Appointment.fromJson({...appointmentJson, 'id': 30, 'status': 'cancelled'});

  late MockAppointmentRepository repo;

  setUp(() => repo = MockAppointmentRepository());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(AppScope(
      services: testServices(appointments: repo),
      child: const MaterialApp(home: MyAppointmentsScreen()),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('lists serials with status, and only active ones offer Pay/Cancel', (tester) async {
    when(() => repo.mine()).thenAnswer((_) async => [upcoming, cancelled]);
    await pump(tester);

    expect(find.text('2 appointment(s)'), findsOneWidget);
    expect(find.text('BOOKED'), findsOneWidget);
    expect(find.text('CANCELLED'), findsOneWidget);
    expect(find.text('Pay'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('cancelling asks first, calls the API and reloads the list', (tester) async {
    var loads = 0;
    when(() => repo.mine()).thenAnswer((_) async {
      loads++;
      return loads == 1 ? [upcoming] : [Appointment.fromJson({...appointmentJson, 'status': 'cancelled'})];
    });
    when(() => repo.cancel(31)).thenAnswer((_) async => cancelled);
    await pump(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel this serial?'), findsOneWidget);
    await tester.tap(find.text('Cancel serial'));
    await tester.pumpAndSettle();

    verify(() => repo.cancel(31)).called(1);
    expect(loads, 2);
    expect(find.text('CANCELLED'), findsOneWidget);
  });

  testWidgets('a server refusal to cancel is shown in a snackbar', (tester) async {
    when(() => repo.mine()).thenAnswer((_) async => [upcoming]);
    when(() => repo.cancel(any())).thenThrow(
        ApiException(409, 'TOO_LATE_TO_CANCEL', 'Past appointments cannot be cancelled.'));
    await pump(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel serial'));
    await tester.pumpAndSettle();

    expect(find.text('Past appointments cannot be cancelled.'), findsOneWidget);
  });
}
