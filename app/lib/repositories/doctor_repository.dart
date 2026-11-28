import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/models/directory_query.dart';
import 'package:healthfinder/models/doctor_model.dart';

/// Screens depend on this interface, not on HTTP, so widget tests can
/// pass a mock and a future offline cache can be added without UI changes.
abstract class DoctorRepository {
  Future<List<Doctor>> search(DirectoryQuery query);

  Future<Doctor> byId(String id);
}

class ApiDoctorRepository implements DoctorRepository {
  ApiDoctorRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Doctor>> search(DirectoryQuery query) async {
    final json = await _api.get('/api/doctors', query: query.toQueryParameters());
    return (json['data'] as List<dynamic>)
        .map((d) => Doctor.fromJson(d as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Doctor> byId(String id) async {
    final json = await _api.get('/api/doctors/${Uri.encodeComponent(id)}');
    return Doctor.fromJson(json['data'] as Map<String, dynamic>);
  }
}
