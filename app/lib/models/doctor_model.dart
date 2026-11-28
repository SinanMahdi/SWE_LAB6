import 'package:healthfinder/data/dropdown_menu_data.dart';

/// Reads an enum value from the API code, failing loudly on unknown codes.
T enumFromCode<T extends Enum>(List<T> values, Object? code, String field) {
  for (final value in values) {
    if (value.name == code) return value;
  }
  throw FormatException('Unknown $field code: $code');
}

class ChamberSession {
  const ChamberSession(
      {required this.weekday, required this.start, required this.end});

  /// ISO-8601 weekday: 1 = Monday ... 7 = Sunday (same as DateTime.weekday).
  final int weekday;
  final String start;
  final String end;

  static const _dayNames = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];

  String get label => '${_dayNames[weekday - 1]} $start-$end';

  factory ChamberSession.fromJson(Map<String, dynamic> json) => ChamberSession(
        weekday: json['weekday'] as int,
        start: json['start'] as String,
        end: json['end'] as String,
      );
}

class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.division,
    required this.district,
    required this.speciality,
    required this.contact,
    required this.degrees,
    required this.chamberDetails,
    this.consultationFee = 0,
    this.dailyCapacity = 0,
    this.schedule = const [],
  });

  final String id;
  final String name;
  final Divisions division;
  final Districts district;
  final DoctorSpeciality speciality;
  final String contact;
  final String degrees;
  final String chamberDetails;

  /// Fee in whole taka.
  final int consultationFee;
  final int dailyCapacity;
  final List<ChamberSession> schedule;

  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
        id: json['id'] as String,
        name: json['name'] as String,
        division: enumFromCode(Divisions.values, json['division'], 'division'),
        district: enumFromCode(Districts.values, json['district'], 'district'),
        speciality: enumFromCode(
            DoctorSpeciality.values, json['speciality'], 'speciality'),
        contact: json['contact'] as String,
        degrees: json['degrees'] as String,
        chamberDetails: json['chamberDetails'] as String? ?? '',
        consultationFee: json['consultationFee'] as int? ?? 0,
        dailyCapacity: json['dailyCapacity'] as int? ?? 0,
        schedule: (json['schedule'] as List<dynamic>? ?? const [])
            .map((s) => ChamberSession.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}
