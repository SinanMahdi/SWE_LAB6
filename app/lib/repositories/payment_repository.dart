import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/models/payment.dart';

abstract class PaymentRepository {
  Future<PaymentQuote> quote(int appointmentId);

  /// [details] holds the method-specific field: wallet or cardNumber.
  Future<PaymentReceipt> pay(int appointmentId, String method, Map<String, String> details);
}

class ApiPaymentRepository implements PaymentRepository {
  ApiPaymentRepository(this._api);

  final ApiClient _api;

  @override
  Future<PaymentQuote> quote(int appointmentId) async {
    final json = await _api.get('/api/appointments/$appointmentId/fee');
    return PaymentQuote.fromJson(json['data'] as Map<String, dynamic>);
  }

  @override
  Future<PaymentReceipt> pay(
      int appointmentId, String method, Map<String, String> details) async {
    final json = await _api.post('/api/appointments/$appointmentId/pay',
        body: {'method': method, ...details});
    return PaymentReceipt.fromJson(json['data'] as Map<String, dynamic>);
  }
}
