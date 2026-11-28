import 'package:flutter/material.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/models/appointment.dart';
import 'package:healthfinder/screens/payment_screen.dart';
import 'package:healthfinder/widgets/async_list_view.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  Key _listKey = UniqueKey();

  Future<void> _cancel(Appointment a) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this serial?'),
        content: Text('${a.doctorName}, ${shortDate(a.date)}, serial ${a.serial}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cancel serial')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await AppScope.of(context).appointments.cancel(a.id);
      if (mounted) setState(() => _listKey = UniqueKey()); // reload the list
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _pay(Appointment a) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => PaymentScreen(appointment: a)));
    if (mounted) setState(() => _listKey = UniqueKey()); // status may have changed
  }

  @override
  Widget build(BuildContext context) {
    final repository = AppScope.of(context).appointments;
    return Scaffold(
      appBar: AppBar(title: const Text('My Appointments')),
      body: AsyncListView<Appointment>(
        key: _listKey,
        load: repository.mine,
        emptyMessage: 'You have no appointments yet.',
        countLabel: (n) => '$n appointment(s)',
        itemBuilder: (context, a) =>
            _AppointmentCard(appointment: a, onCancel: () => _cancel(a), onPay: () => _pay(a)),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard(
      {required this.appointment, required this.onCancel, required this.onPay});

  final Appointment appointment;
  final VoidCallback onCancel;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final colors = {
      AppointmentStatus.booked: Colors.orange,
      AppointmentStatus.confirmed: Colors.green,
      AppointmentStatus.cancelled: Colors.grey,
    };
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        title: Text(a.doctorName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${shortDate(a.date)} · Serial ${a.serial}'
            '${a.reportingTime == null ? '' : ' · ${a.reportingTime}'} · ৳${a.fee}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(a.status.name.toUpperCase(),
                style: TextStyle(color: colors[a.status], fontWeight: FontWeight.bold)),
            if (a.status == AppointmentStatus.booked && a.canCancel(DateTime.now()))
              InkWell(
                onTap: onPay,
                child: const Text('Pay', style: TextStyle(color: Colors.blue)),
              ),
            if (a.canCancel(DateTime.now()))
              InkWell(
                onTap: onCancel,
                child: const Text('Cancel', style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }
}
