import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/appointment.dart';
import 'package:healthfinder/models/payment.dart';
import 'package:healthfinder/screens/payment_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../models/appointment_model_test.dart' show appointmentJson;
import '../support/fakes.dart';

void main() {
  late MockPaymentRepository payments;

  setUpAll(() => registerFallbackValue(<String, String>{}));
  setUp(() {
    payments = MockPaymentRepository();
    when(() => payments.quote(31))
        .thenAnswer((_) async => const PaymentQuote(policy: 'standard', amountPoisha: 50000));
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(AppScope(
      services: testServices(payments: payments),
      child: MaterialApp(
          home: PaymentScreen(appointment: Appointment.fromJson(appointmentJson))),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the quoted amount and the three methods', (tester) async {
    await pump(tester);

    expect(find.text('Amount: ৳500.00'), findsOneWidget);
    expect(find.text('bKash'), findsOneWidget);
    expect(find.text('Card'), findsOneWidget);
    expect(find.text('Pay at the chamber'), findsOneWidget);
  });

  testWidgets('bKash payment sends the wallet and shows the transaction id', (tester) async {
    when(() => payments.pay(31, 'bkash', any())).thenAnswer((_) async => const PaymentReceipt(
        status: 'paid', amountPoisha: 50000, reference: 'TRX9', method: 'bkash'));
    await pump(tester);

    await tester.enterText(find.widgetWithText(TextField, 'bKash wallet number'), '01712345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Pay now'));
    await tester.pumpAndSettle();

    verify(() => payments.pay(31, 'bkash', {'wallet': '01712345678'})).called(1);
    expect(find.text('Payment successful'), findsOneWidget);
    expect(find.textContaining('TRX9'), findsOneWidget);
  });

  testWidgets('a declined payment shows the reason', (tester) async {
    when(() => payments.pay(any(), any(), any()))
        .thenThrow(ApiException(409, 'PAYMENT_DECLINED', 'Insufficient Balance'));
    await pump(tester);

    await tester.enterText(find.widgetWithText(TextField, 'bKash wallet number'), '01700000000');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Pay now'));
    await tester.pumpAndSettle();

    expect(find.text('Insufficient Balance'), findsOneWidget);
  });
}
