import 'package:flutter/material.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/core/money.dart';
import 'package:healthfinder/models/appointment.dart';
import 'package:healthfinder/models/payment.dart';

enum _Method { bkash, card, cash }

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.appointment, this.returnHomeWhenDone = false});
  final Appointment appointment;

  /// True when opened from the booking flow: "Done" then goes back to the
  /// home menu instead of the doctor page three screens down (found by the
  /// Selenium booking test).
  final bool returnHomeWhenDone;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late Future<PaymentQuote> _quote;
  _Method _method = _Method.bkash;
  final _wallet = TextEditingController();
  final _card = TextEditingController();
  PaymentReceipt? _receipt;
  String? _error;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _quote = AppScope.of(context).payments.quote(widget.appointment.id);
  }

  @override
  void dispose() {
    _wallet.dispose();
    _card.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final details = switch (_method) {
      _Method.bkash => {'wallet': _wallet.text.trim()},
      _Method.card => {'cardNumber': _card.text.trim()},
      _Method.cash => <String, String>{},
    };
    try {
      final receipt = await AppScope.of(context)
          .payments
          .pay(widget.appointment.id, _method.name, details);
      if (mounted) setState(() => _receipt = receipt);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.fields.values.isNotEmpty ? e.fields.values.first : e.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pay for serial')),
      body: _receipt != null ? _done(context, _receipt!) : _form(context),
    );
  }

  Widget _form(BuildContext context) {
    final theme = Theme.of(context);
    final a = widget.appointment;
    return FutureBuilder<PaymentQuote>(
      future: _quote,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
        final quote = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('${a.doctorName} · ${shortDate(a.date)} · Serial ${a.serial}',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Amount: ${formatTaka(quote.amountPoisha)}',
                style: theme.textTheme.headlineSmall),
            if (quote.policy == 'follow_up')
              const Text('Follow-up visit within 30 days: half fee.'),
            const SizedBox(height: 16),
            RadioGroup<_Method>(
              groupValue: _method,
              onChanged: (m) => setState(() => _method = m!),
              child: const Column(
                children: [
                  RadioListTile(value: _Method.bkash, title: Text('bKash')),
                  RadioListTile(value: _Method.card, title: Text('Card')),
                  RadioListTile(value: _Method.cash, title: Text('Pay at the chamber')),
                ],
              ),
            ),
            if (_method == _Method.bkash)
              TextField(
                controller: _wallet,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'bKash wallet number'),
              ),
            if (_method == _Method.card)
              TextField(
                controller: _card,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Card number', helperText: 'Sandbox: 4242 4242 4242 4242'),
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _busy ? null : _pay,
              child: Text(_method == _Method.cash ? 'Confirm' : 'Pay now'),
            ),
          ],
        );
      },
    );
  }

  Widget _done(BuildContext context, PaymentReceipt r) {
    final paid = r.status == 'paid';
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(paid ? Icons.verified : Icons.schedule, size: 72, color: Colors.green),
          const SizedBox(height: 16),
          Text(paid ? 'Payment successful' : 'Serial confirmed',
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            paid
                ? 'Paid ${formatTaka(r.amountPoisha)} by ${r.method}. Transaction: ${r.reference}'
                : 'Please pay ${formatTaka(r.amountPoisha)} at the chamber.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
              onPressed: () => widget.returnHomeWhenDone
                  ? Navigator.of(context).popUntil((route) => route.isFirst)
                  : Navigator.of(context).pop(true),
              child: const Text('Done')),
        ],
      ),
    );
  }
}
