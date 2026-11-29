import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/core/session.dart';
import 'package:healthfinder/models/directory_query.dart';
import 'package:healthfinder/models/hospital_model.dart';
import 'package:healthfinder/data/dropdown_menu_data.dart';
import 'package:healthfinder/screens/doctor_search_screen.dart';
import 'package:healthfinder/screens/hospital_search_screen.dart';
import 'package:healthfinder/screens/start_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';

void main() {
  setUpAll(() => registerFallbackValue(const DirectoryQuery()));

  testWidgets('doctor search sends the typed name and shows the results screen', (tester) async {
    final doctors = MockDoctorRepository();
    when(() => doctors.search(any())).thenAnswer((_) async => []);
    await tester.pumpWidget(AppScope(
      services: testServices(doctors: doctors),
      child: const MaterialApp(home: DoctorSearchScreen()),
    ));

    await tester.enterText(find.widgetWithText(TextField, 'Doctor Name'), ' Rahman ');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    final query = verify(() => doctors.search(captureAny())).captured.single as DirectoryQuery;
    expect(query.toQueryParameters(), {'name': 'Rahman', 'perPage': '50'});
    expect(find.text('Available Doctors'), findsOneWidget);
  });

  testWidgets('hospital search lists hospitals with their address', (tester) async {
    final hospitals = MockHospitalRepository();
    when(() => hospitals.search(any())).thenAnswer((_) async => [
          const Hospital(
              id: 'H001',
              name: 'Barguna General Hospital',
              division: Divisions.barisal,
              district: Districts.barguna,
              address: 'Sadar Road, Barguna',
              contact: '043-123456'),
        ]);
    await tester.pumpWidget(AppScope(
      services: testServices(hospitals: hospitals),
      child: const MaterialApp(home: HospitalSearchScreen()),
    ));

    await tester.enterText(find.widgetWithText(TextField, 'Hospital Name'), 'Barguna');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('1 hospital(s) found'), findsOneWidget);
    expect(find.text('Barguna General Hospital'), findsOneWidget);
    expect(find.textContaining('Sadar Road'), findsOneWidget);
  });

  testWidgets('guests are asked to log in before opening My Appointments', (tester) async {
    final session = SessionController(MockAuthRepository(), MemorySessionStore())..continueAsGuest();
    await tester.pumpWidget(AppScope(
      services: testServices(session: session),
      child: const MaterialApp(home: StartScreen()),
    ));

    await tester.tap(find.text('My Appointments'));
    await tester.pump();

    expect(find.text('Please log in to use this feature.'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget, reason: 'guests see Log in instead of Log out');
  });
}
