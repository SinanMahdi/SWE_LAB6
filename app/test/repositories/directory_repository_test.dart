import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/data/dropdown_menu_data.dart';
import 'package:healthfinder/models/directory_query.dart';
import 'package:healthfinder/repositories/doctor_repository.dart';
import 'package:healthfinder/repositories/hospital_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../models/doctor_model_test.dart' show doctorJson;

void main() {
  test('ApiDoctorRepository.search sends filters and parses the page', () async {
    late Uri seen;
    final repo = ApiDoctorRepository(ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((request) async {
        seen = request.url;
        return http.Response(
          jsonEncode({
            'data': [doctorJson],
            'meta': {'page': 1, 'perPage': 50, 'total': 1},
          }),
          200,
        );
      }),
    ));

    final doctors = await repo.search(
        const DirectoryQuery(speciality: DoctorSpeciality.general_physician));

    expect(seen.path, '/api/doctors');
    expect(seen.queryParameters['speciality'], 'general_physician');
    expect(doctors.single.name, 'Dr. Jamal Uddin');
  });

  test('ApiDoctorRepository.byId reads one doctor', () async {
    final repo = ApiDoctorRepository(ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/doctors/B001');
        return http.Response(jsonEncode({'data': doctorJson}), 200);
      }),
    ));

    expect((await repo.byId('B001')).id, 'B001');
  });

  test('ApiHospitalRepository.search parses hospitals', () async {
    final repo = ApiHospitalRepository(ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((_) async => http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 'H001',
                  'name': 'Barguna General Hospital',
                  'division': 'barisal',
                  'district': 'barguna',
                  'address': 'Sadar Road',
                  'contact': '043-123456',
                  'email': 'info@example.org',
                  'website': null,
                }
              ],
              'meta': {'page': 1, 'perPage': 50, 'total': 1},
            }),
            200,
          )),
    ));

    final hospitals = await repo.search(const DirectoryQuery());

    expect(hospitals.single.email, 'info@example.org');
  });
}
