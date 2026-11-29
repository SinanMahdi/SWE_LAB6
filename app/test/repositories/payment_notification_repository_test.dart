import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/repositories/notification_repository.dart';
import 'package:healthfinder/repositories/payment_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('payment repository quotes and pays through the right routes', () async {
    final seen = <String>[];
    late Map<String, dynamic> payBody;
    final repo = ApiPaymentRepository(ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((request) async {
        seen.add('${request.method} ${request.url.path}');
        if (request.method == 'GET') {
          return http.Response(jsonEncode({'data': {'policy': 'follow_up', 'amountPoisha': 40000}}), 200);
        }
        payBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
            jsonEncode({
              'data': {'id': 5, 'appointmentId': 31, 'method': 'card', 'amountPoisha': 40000,
                'status': 'paid', 'reference': 'CARD-4242', 'policy': 'follow_up'}
            }),
            201);
      }),
    ));

    final quote = await repo.quote(31);
    final receipt = await repo.pay(31, 'card', {'cardNumber': '4242424242424242'});

    expect(quote.policy, 'follow_up');
    expect(quote.amountPoisha, 40000);
    expect(payBody, {'method': 'card', 'cardNumber': '4242424242424242'});
    expect(receipt.reference, 'CARD-4242');
    expect(seen, ['GET /api/appointments/31/fee', 'POST /api/appointments/31/pay']);
  });

  test('notification repository lists and marks read', () async {
    final seen = <String>[];
    final repo = ApiNotificationRepository(ApiClient(
      baseUrl: 'http://api.test',
      httpClient: MockClient((request) async {
        seen.add('${request.method} ${request.url.path}');
        if (request.method == 'POST') return http.Response('', 204);
        return http.Response(
            jsonEncode({
              'data': [
                {'id': 4, 'title': 'Serial 3 booked', 'body': 'x', 'read': false, 'createdAt': '2026-12-01 10:00:00'}
              ]
            }),
            200);
      }),
    ));

    final items = await repo.mine();
    await repo.markRead(items.single.id);

    expect(items.single.title, 'Serial 3 booked');
    expect(seen, ['GET /api/notifications', 'POST /api/notifications/4/read']);
  });
}
