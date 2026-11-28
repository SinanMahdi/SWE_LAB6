import 'package:flutter/widgets.dart';
import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/core/session.dart';
import 'package:healthfinder/repositories/appointment_repository.dart';
import 'package:healthfinder/repositories/auth_repository.dart';
import 'package:healthfinder/repositories/doctor_repository.dart';
import 'package:healthfinder/repositories/hospital_repository.dart';
import 'package:healthfinder/repositories/notification_repository.dart';
import 'package:healthfinder/repositories/payment_repository.dart';

/// Everything the screens need from the outside world. Production code
/// uses [AppServices.live]; tests pass mocks to the plain constructor.
class AppServices {
  AppServices({
    required this.doctors,
    required this.hospitals,
    required this.session,
    required this.appointments,
    required this.payments,
    required this.notifications,
  });

  factory AppServices.live(String baseUrl) {
    late final SessionController session;
    final api = ApiClient(baseUrl: baseUrl, tokenProvider: () async => session.token);
    session = SessionController(ApiAuthRepository(api), PrefsSessionStore());
    return AppServices(
      doctors: ApiDoctorRepository(api),
      hospitals: ApiHospitalRepository(api),
      session: session,
      appointments: ApiAppointmentRepository(api),
      payments: ApiPaymentRepository(api),
      notifications: ApiNotificationRepository(api),
    );
  }

  final DoctorRepository doctors;
  final HospitalRepository hospitals;
  final SessionController session;
  final AppointmentRepository appointments;
  final PaymentRepository payments;
  final NotificationRepository notifications;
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
