import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/models/directory_query.dart';
import 'package:healthfinder/models/hospital_model.dart';

abstract class HospitalRepository {
  Future<List<Hospital>> search(DirectoryQuery query);
}

class ApiHospitalRepository implements HospitalRepository {
  ApiHospitalRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Hospital>> search(DirectoryQuery query) async {
    final json =
        await _api.get('/api/hospitals', query: query.toQueryParameters());
    return (json['data'] as List<dynamic>)
        .map((h) => Hospital.fromJson(h as Map<String, dynamic>))
        .toList();
  }
}
