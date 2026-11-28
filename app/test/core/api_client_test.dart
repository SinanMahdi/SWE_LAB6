import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The network is replaced by package:http's MockClient, so no server runs.
void main() {
  test('GET builds the URL from base URL, path and query', () async {
    late Uri seen;
    final api = ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((request) async {
        seen = request.url;
        return http.Response(jsonEncode({'data': []}), 200);
      }),
    );

    await api.get('/api/doctors', query: {'speciality': 'cardiologist'});

    expect(seen.toString(), 'http://api.test/api/doctors?speciality=cardiologist');
  });

  test('sends the bearer token when one is available', () async {
    late http.Request seen;
    final api = ApiClient(
      baseUrl: 'http://api.test',
      tokenProvider: () async => 'secret-token',
      httpClient: MockClient((request) async {
        seen = request;
        return http.Response('{"data":{}}', 200);
      }),
    );

    await api.post('/api/appointments', body: {'doctorId': 'B001'});

    expect(seen.headers['Authorization'], 'Bearer secret-token');
    expect(jsonDecode(seen.body), {'doctorId': 'B001'});
  });

  test('turns the API error format into an ApiException', () async {
    final api = ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((_) async => http.Response(
            jsonEncode({
              'error': {
                'code': 'VALIDATION_FAILED',
                'message': 'Some fields are invalid.',
                'fields': {'phone': 'Phone number is invalid.'},
              }
            }),
            422,
          )),
    );

    expect(
      () => api.get('/api/anything'),
      throwsA(isA<ApiException>()
          .having((e) => e.statusCode, 'statusCode', 422)
          .having((e) => e.code, 'code', 'VALIDATION_FAILED')
          .having((e) => e.fields['phone'], 'phone error', 'Phone number is invalid.')),
    );
  });

  test('network failure becomes a friendly ApiException', () async {
    final api = ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((_) async => throw http.ClientException('refused')),
    );

    expect(
      () => api.get('/api/doctors'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NETWORK')),
    );
  });
}
