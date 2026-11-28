import 'package:healthfinder/data/dropdown_menu_data.dart';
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
}
