import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/models/appointment.dart';

const appointmentJson = {
  'id': 31,
  'doctorId': 'B001',
  'doctorName': 'Dr. Jamal Uddin',
  'date': '2026-12-05',
  'serial': 3,
  'reportingTime': '09:30',
  'status': 'booked',
  'fee': 500,
};

void main() {
  test('Appointment.fromJson reads serial, time, status and fee', () {
    final a = Appointment.fromJson(appointmentJson);

    expect(a.serial, 3);
    expect(a.reportingTime, '09:30');
    expect(a.status, AppointmentStatus.booked);
    expect(a.fee, 500);
    expect(a.date, DateTime(2026, 12, 5));
  });

  test('only active appointments from today on can be cancelled', () {
    final today = DateTime(2026, 12, 5);
    final booked = Appointment.fromJson(appointmentJson);
    final cancelled = Appointment.fromJson({...appointmentJson, 'status': 'cancelled'});
    final past = Appointment.fromJson({...appointmentJson, 'date': '2026-12-04'});

    expect(booked.canCancel(today), isTrue);
    expect(cancelled.canCancel(today), isFalse);
    expect(past.canCancel(today), isFalse);
  });

  test('AvailableDay has a short label for the date chips', () {
    final day = AvailableDay.fromJson(
        {'date': '2026-12-05', 'weekday': 6, 'start': '09:00', 'end': '13:00', 'remaining': 12});

    expect(day.label, 'Sat 5 Dec');
    expect(day.remaining, 12);
  });
}
