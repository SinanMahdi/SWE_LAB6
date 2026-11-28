import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/data/dropdown_menu_data.dart';
import 'package:healthfinder/models/directory_query.dart';

void main() {
  group('DirectoryQuery.toQueryParameters', () {
    test('empty query sends no filters', () {
      expect(const DirectoryQuery().toQueryParameters(), isEmpty);
    });

    test('enum filters are sent as the API codes', () {
      const query = DirectoryQuery(
        division: Divisions.chattogram,
        district: Districts.coxs_bazar,
        speciality: DoctorSpeciality.ent_specialist,
      );

      expect(query.toQueryParameters(), {
        'division': 'chattogram',
        'district': 'coxs_bazar',
        'speciality': 'ent_specialist',
      });
    });

    test('name is trimmed and blank names are left out', () {
      expect(const DirectoryQuery(name: '  Rahman ').toQueryParameters(),
          {'name': 'Rahman'});
      expect(const DirectoryQuery(name: '   ').toQueryParameters(), isEmpty);
    });

    test('page size can be raised for the result list', () {
      expect(const DirectoryQuery(perPage: 50).toQueryParameters(),
          {'perPage': '50'});
    });
  });
}
