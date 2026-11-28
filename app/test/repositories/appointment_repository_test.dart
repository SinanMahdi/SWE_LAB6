import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/repositories/appointment_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../models/appointment_model_test.dart' show appointmentJson;

void main() {
  test('book posts doctor and ISO date, returns the serial', () async {
    late http.Request seen;
    final repo = ApiAppointmentRepository(ApiClient(
      baseUrl: 'http://api.test',
      tokenProvider: () async => 'tok',
      httpClient: MockClient((request) async {
        seen = request;
        return http.Response(jsonEncode({'data': appointmentJson}), 201);
      }),
    ));

    final a = await repo.book('B001', DateTime(2026, 12, 5));

    expect(seen.url.path, '/api/appointments');
    expect(jsonDecode(seen.body), {'doctorId': 'B001', 'date': '2026-12-05'});
    expect(seen.headers['Authorization'], 'Bearer tok');
    expect(a.serial, 3);
  });

  test('availability and mine parse lists; cancel hits the cancel route', () async {
    final paths = <String>[];
    final repo = ApiAppointmentRepository(ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((request) async {
        paths.add('${request.method} ${request.url.path}');
        if (request.url.path.endsWith('/availability')) {
          return http.Response(
              jsonEncode({
                'data': [
                  {'date': '2026-12-05', 'weekday': 6, 'start': '09:00', 'end': '13:00', 'remaining': 3}
                ]
              }),
              200);
        }
        if (request.url.path.endsWith('/cancel')) {
          return http.Response(jsonEncode({'data': {...appointmentJson, 'status': 'cancelled'}}), 200);
        }
        return http.Response(jsonEncode({'data': [appointmentJson]}), 200);
      }),
    ));

    expect((await repo.availability('B001')).single.remaining, 3);
    expect((await repo.mine()).single.doctorName, 'Dr. Jamal Uddin');
    expect((await repo.cancel(31)).status.name, 'cancelled');
    expect(paths, [
      'GET /api/doctors/B001/availability',
      'GET /api/appointments',
      'POST /api/appointments/31/cancel',
    ]);
  });
}
