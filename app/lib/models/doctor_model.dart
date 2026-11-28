import 'package:healthfinder/data/dropdown_menu_data.dart';

class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.division,
    required this.district,
    required this.speciality,
    required this.contact,
    required this.degrees,
    required this.chamberDetails, // 🔹 NEW FIELD
  });

  final String id;
  final String name;
  final Divisions division;
  final Districts district;
  final DoctorSpeciality speciality;
  final String contact;
  final String degrees;
  final String chamberDetails; // 🔹 NEW FIELD
}
