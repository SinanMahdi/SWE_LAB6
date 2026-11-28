import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/models/appointment.dart';

abstract class AppointmentRepository {
  Future<List<AvailableDay>> availability(String doctorId);

  Future<Appointment> book(String doctorId, DateTime date);

  Future<List<Appointment>> mine();

  Future<Appointment> cancel(int appointmentId);
}

class ApiAppointmentRepository implements AppointmentRepository {
  ApiAppointmentRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<AvailableDay>> availability(String doctorId) async {
    final json =
        await _api.get('/api/doctors/${Uri.encodeComponent(doctorId)}/availability');
    return (json['data'] as List<dynamic>)
        .map((d) => AvailableDay.fromJson(d as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Appointment> book(String doctorId, DateTime date) async {
    final json = await _api.post('/api/appointments',
        body: {'doctorId': doctorId, 'date': isoDate(date)});
    return Appointment.fromJson(json['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<Appointment>> mine() async {
    final json = await _api.get('/api/appointments');
    return (json['data'] as List<dynamic>)
        .map((a) => Appointment.fromJson(a as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Appointment> cancel(int appointmentId) async {
    final json = await _api.post('/api/appointments/$appointmentId/cancel');
    return Appointment.fromJson(json['data'] as Map<String, dynamic>);
  }
}
