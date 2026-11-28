import 'package:flutter/material.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/appointment.dart';
import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/screens/my_appointments_screen.dart';
import 'package:healthfinder/screens/payment_screen.dart';

/// Pick one of the doctor's next open chamber days and take a serial.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.doctor});
  final Doctor doctor;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late Future<List<AvailableDay>> _days;
  AvailableDay? _selected;
  Appointment? _booked;
  String? _error;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _days = AppScope.of(context).appointments.availability(widget.doctor.id);
  }

  Future<void> _confirm() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final booked =
          await AppScope.of(context).appointments.book(widget.doctor.id, _selected!.date);
      if (mounted) setState(() => _booked = booked);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Book ${widget.doctor.name}')),
      body: _booked != null ? _confirmation(context, _booked!) : _picker(context),
    );
  }

  Widget _picker(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<List<AvailableDay>>(
      future: _days,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('${snapshot.error}'));
        }
        final days = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Consultation fee: ৳${widget.doctor.consultationFee}',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            Text('Choose a chamber day', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            if (days.isEmpty)
              const Text('No open serials in the next two weeks.')
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final day in days)
                    ChoiceChip(
                      selected: _selected == day,
                      onSelected: (_) => setState(() => _selected = day),
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(day.label),
                          Text(day.remaining == 1 ? '1 seat left' : '${day.remaining} seats left',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                ],
              ),
            if (_selected != null) ...[
              const SizedBox(height: 16),
              Text('Chamber hours: ${_selected!.start} - ${_selected!.end}'),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_selected == null || _busy) ? null : _confirm,
              child: const Text('Confirm booking'),
            ),
          ],
        );
      },
    );
  }

  Widget _confirmation(BuildContext context, Appointment a) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.check_circle, size: 72, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text('Serial ${a.serial} confirmed',
              textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Please arrive by ${a.reportingTime ?? 'chamber time'} on ${shortDate(a.date)}.\n'
            'Fee: ৳${a.fee}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(
                    builder: (_) => PaymentScreen(appointment: a, returnHomeWhenDone: true))),
            child: const Text('Pay now'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const MyAppointmentsScreen())),
            child: const Text('My appointments'),
          ),
        ],
      ),
    );
  }
}
