import 'package:healthfinder/data/dropdown_menu_data.dart';
import 'package:healthfinder/models/doctor_model.dart' show enumFromCode;

class Hospital {
  final String id;
  final String name;
  final Divisions division;
  final Districts district;
  final String address;
  final String contact;
  final String? email;
  final String? website;

  const Hospital({
    required this.id,
    required this.name,
    required this.division,
    required this.district,
    required this.address,
    required this.contact,
    this.email,
    this.website,
  });

  factory Hospital.fromJson(Map<String, dynamic> json) => Hospital(
        id: json['id'] as String,
        name: json['name'] as String,
        division: enumFromCode(Divisions.values, json['division'], 'division'),
        district: enumFromCode(Districts.values, json['district'], 'district'),
        address: json['address'] as String,
        contact: json['contact'] as String,
        email: json['email'] as String?,
        website: json['website'] as String?,
      );
}
