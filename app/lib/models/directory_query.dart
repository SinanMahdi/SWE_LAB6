import 'package:healthfinder/data/dropdown_menu_data.dart';

/// Search filters chosen on the search screens. Null means "any".
class DirectoryQuery {
  const DirectoryQuery({
    this.division,
    this.district,
    this.speciality,
    this.name,
    this.perPage,
  });

  final Divisions? division;
  final Districts? district;
  final DoctorSpeciality? speciality;
  final String? name;
  final int? perPage;

  Map<String, String> toQueryParameters() {
    final trimmed = name?.trim() ?? '';
    return {
      if (division != null) 'division': division!.name,
      if (district != null) 'district': district!.name,
      if (speciality != null) 'speciality': speciality!.name,
      if (trimmed.isNotEmpty) 'name': trimmed,
      if (perPage != null) 'perPage': '$perPage',
    };
  }
}
