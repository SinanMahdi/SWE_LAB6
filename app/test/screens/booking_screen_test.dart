import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/core/session.dart';
import 'package:healthfinder/models/appointment.dart';
import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/screens/booking_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../models/appointment_model_test.dart' show appointmentJson;
import '../models/doctor_model_test.dart' show doctorJson;
import '../support/fakes.dart';

void main() {
  late MockAppointmentRepository appointments;

  setUpAll(() => registerFallbackValue(DateTime(2026)));
  setUp(() {
    appointments = MockAppointmentRepository();
    when(() => appointments.availability('B001')).thenAnswer((_) async => [
          AvailableDay.fromJson(
              {'date': '2026-12-05', 'weekday': 6, 'start': '09:00', 'end': '13:00', 'remaining': 12}),
          AvailableDay.fromJson(
              {'date': '2026-12-07', 'weekday': 1, 'start': '09:00', 'end': '13:00', 'remaining': 1}),
        ]);
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(AppScope(
      services: AppServices(
        doctors: MockDoctorRepository(),
        hospitals: MockHospitalRepository(),
        session: SessionController(MockAuthRepository(), MemorySessionStore()),
        appointments: appointments,
      ),
      child: MaterialApp(home: BookingScreen(doctor: Doctor.fromJson(doctorJson))),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows open days with seats left and the fee', (tester) async {
    await pump(tester);

    expect(find.text('Sat 5 Dec'), findsOneWidget);
    expect(find.text('Mon 7 Dec'), findsOneWidget);
    expect(find.text('1 seat left'), findsOneWidget);
    expect(find.text('Consultation fee: ৳500'), findsOneWidget);
  });

  testWidgets('confirm is disabled until a day is picked, then books it', (tester) async {
    when(() => appointments.book('B001', any()))
        .thenAnswer((_) async => Appointment.fromJson(appointmentJson));
    await pump(tester);

    final confirm = find.widgetWithText(ElevatedButton, 'Confirm booking');
    expect(tester.widget<ElevatedButton>(confirm).onPressed, isNull);

    await tester.tap(find.text('Sat 5 Dec'));
    await tester.pump();
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    verify(() => appointments.book('B001', DateTime(2026, 12, 5))).called(1);
    expect(find.text('Serial 3 confirmed'), findsOneWidget);
    expect(find.textContaining('Please arrive by 09:30'), findsOneWidget);
  });

  testWidgets('a business-rule error from the server is shown', (tester) async {
    when(() => appointments.book(any(), any())).thenThrow(ApiException(
        409, 'ALREADY_BOOKED', 'You already have a serial with this doctor on this day.'));
    await pump(tester);

    await tester.tap(find.text('Mon 7 Dec'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Confirm booking'));
    await tester.pumpAndSettle();

    expect(find.text('You already have a serial with this doctor on this day.'), findsOneWidget);
  });
}
