import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/data/dropdown_menu_data.dart';
import 'package:healthfinder/models/doctor_model.dart';
import 'package:healthfinder/models/hospital_model.dart';

const doctorJson = {
  'id': 'B001',
  'name': 'Dr. Jamal Uddin',
  'division': 'barisal',
  'district': 'barguna',
  'speciality': 'general_physician',
  'contact': '01950000001',
  'degrees': 'MBBS',
  'chamberDetails': 'Barisal General Hospital',
  'consultationFee': 500,
  'dailyCapacity': 20,
  'schedule': [
    {'weekday': 6, 'start': '09:00', 'end': '13:00'},
  ],
};

void main() {
  test('Doctor.fromJson maps API codes to the app enums', () {
    final doctor = Doctor.fromJson(doctorJson);

    expect(doctor.id, 'B001');
    expect(doctor.division, Divisions.barisal);
    expect(doctor.district, Districts.barguna);
    expect(doctor.speciality, DoctorSpeciality.general_physician);
    expect(doctor.consultationFee, 500);
    expect(doctor.schedule.single.weekday, 6);
    expect(doctor.schedule.single.label, 'Saturday 09:00-13:00');
  });

  test('Doctor.fromJson rejects unknown codes instead of guessing', () {
    final bad = Map<String, dynamic>.from(doctorJson)..['speciality'] = 'wizard';

    expect(() => Doctor.fromJson(bad), throwsA(isA<FormatException>()));
  });

  test('Hospital.fromJson keeps optional email and website nullable', () {
    final hospital = Hospital.fromJson({
      'id': 'H001',
      'name': 'Barguna General Hospital',
      'division': 'barisal',
      'district': 'barguna',
      'address': 'Sadar Road, Barguna',
      'contact': '043-123456',
      'email': null,
      'website': null,
    });

    expect(hospital.name, 'Barguna General Hospital');
    expect(hospital.email, isNull);
    expect(hospital.district, Districts.barguna);
  });
}
