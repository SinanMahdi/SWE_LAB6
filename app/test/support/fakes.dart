import 'package:healthfinder/core/app_scope.dart';
import 'package:healthfinder/core/session.dart';
import 'package:healthfinder/models/app_user.dart';
import 'package:healthfinder/repositories/appointment_repository.dart';
import 'package:healthfinder/repositories/auth_repository.dart';
import 'package:healthfinder/repositories/doctor_repository.dart';
import 'package:healthfinder/repositories/hospital_repository.dart';
import 'package:healthfinder/repositories/notification_repository.dart';
import 'package:healthfinder/repositories/payment_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockDoctorRepository extends Mock implements DoctorRepository {}

class MockHospitalRepository extends Mock implements HospitalRepository {}

/// In-memory replacement for SharedPreferences.
class MemorySessionStore implements SessionStore {
  StoredSession? saved;

  @override
  Future<StoredSession?> read() async => saved;

  @override
  Future<void> write(StoredSession session) async => saved = session;

  @override
  Future<void> clear() async => saved = null;
}

const demoUser = AppUser(id: 1, name: 'Demo Patient', phone: '01712345678');

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

class MockPaymentRepository extends Mock implements PaymentRepository {}

class MockNotificationRepository extends Mock implements NotificationRepository {}

/// AppServices made of mocks; pass only the ones a test cares about.
AppServices testServices({
  DoctorRepository? doctors,
  HospitalRepository? hospitals,
  SessionController? session,
  AppointmentRepository? appointments,
  PaymentRepository? payments,
  NotificationRepository? notifications,
}) =>
    AppServices(
      doctors: doctors ?? MockDoctorRepository(),
      hospitals: hospitals ?? MockHospitalRepository(),
      session: session ?? SessionController(MockAuthRepository(), MemorySessionStore()),
      appointments: appointments ?? MockAppointmentRepository(),
      payments: payments ?? MockPaymentRepository(),
      notifications: notifications ?? MockNotificationRepository(),
    );
