import 'package:flutter/widgets.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/repositories/doctor_repository.dart';
import 'package:healthfinder/repositories/hospital_repository.dart';

/// Everything the screens need from the outside world. Production code
/// uses [AppServices.live]; tests pass mocks to the plain constructor.
class AppServices {
  AppServices({
    required this.doctors,
    required this.hospitals,
  });

  factory AppServices.live(String baseUrl) {
    final api = ApiClient(baseUrl: baseUrl);
    return AppServices(
      doctors: ApiDoctorRepository(api),
      hospitals: ApiHospitalRepository(api),
    );
  }

  final DoctorRepository doctors;
  final HospitalRepository hospitals;
}

/// Makes [AppServices] available to every screen (simple dependency injection).
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
