import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/directory_query.dart';
import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/repositories/doctor_repository.dart';
import 'package:healthfinder/repositories/hospital_repository.dart';
import 'package:healthfinder/screens/filtered_doctors_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../models/doctor_model_test.dart' show doctorJson;

class MockDoctorRepository extends Mock implements DoctorRepository {}

class MockHospitalRepository extends Mock implements HospitalRepository {}

void main() {
  late MockDoctorRepository doctors;

  setUpAll(() => registerFallbackValue(const DirectoryQuery()));
  setUp(() => doctors = MockDoctorRepository());

  Widget harness() => AppScope(
        services: AppServices(doctors: doctors, hospitals: MockHospitalRepository()),
        child: const MaterialApp(
          home: FilteredDoctorsScreen(query: DirectoryQuery(name: 'jamal')),
        ),
      );

  testWidgets('lists the doctors returned by the repository', (tester) async {
    when(() => doctors.search(any()))
        .thenAnswer((_) async => [Doctor.fromJson(doctorJson)]);

    await tester.pumpWidget(harness());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('1 doctor(s) found'), findsOneWidget);
    expect(find.text('Dr. Jamal Uddin'), findsOneWidget);
    final sent = verify(() => doctors.search(captureAny())).captured.single
        as DirectoryQuery;
    expect(sent.name, 'jamal');
  });

  testWidgets('shows a friendly message when nothing matches', (tester) async {
    when(() => doctors.search(any())).thenAnswer((_) async => []);

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(find.text('No doctors found matching your filters.'), findsOneWidget);
  });

  testWidgets('shows the error and retries when the API fails', (tester) async {
    var calls = 0;
    when(() => doctors.search(any())).thenAnswer((_) async {
      calls++;
      if (calls == 1) {
        throw ApiException(0, 'NETWORK', 'Cannot reach the HealthFinder server.');
      }
      return [Doctor.fromJson(doctorJson)];
    });

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();
    expect(find.text('Cannot reach the HealthFinder server.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Jamal Uddin'), findsOneWidget);
    expect(calls, 2);
  });
}
