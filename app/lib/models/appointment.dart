import 'package:healthfinder/models/doctor_model.dart' show enumFromCode;

enum AppointmentStatus { booked, confirmed, cancelled }

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

/// "Sat 5 Dec" - short date used on chips and cards.
String shortDate(DateTime d) => '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

/// "2026-12-05" - the format the API expects.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime _parseDate(String value) {
  final p = value.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

class Appointment {
  const Appointment({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.date,
    required this.serial,
    required this.reportingTime,
    required this.status,
    required this.fee,
  });

  final int id;
  final String doctorId;
  final String doctorName;
  final DateTime date;
  final int serial;
  final String? reportingTime;
  final AppointmentStatus status;

  /// Whole taka.
  final int fee;

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as int,
        doctorId: json['doctorId'] as String,
        doctorName: json['doctorName'] as String,
        date: _parseDate(json['date'] as String),
        serial: json['serial'] as int,
        reportingTime: json['reportingTime'] as String?,
        status: enumFromCode(AppointmentStatus.values, json['status'], 'status'),
        fee: json['fee'] as int,
      );

  bool canCancel(DateTime today) =>
      status != AppointmentStatus.cancelled &&
      !date.isBefore(DateTime(today.year, today.month, today.day));
}

class AvailableDay {
  const AvailableDay(
      {required this.date, required this.start, required this.end, required this.remaining});

  final DateTime date;
  final String start;
  final String end;
  final int remaining;

  String get label => shortDate(date);

  factory AvailableDay.fromJson(Map<String, dynamic> json) => AvailableDay(
        date: _parseDate(json['date'] as String),
        start: json['start'] as String,
        end: json['end'] as String,
        remaining: json['remaining'] as int,
      );
}
