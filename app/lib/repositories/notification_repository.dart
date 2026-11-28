import 'package:healthfinder/core/api_client.dart';
import 'package:healthfinder/models/app_notification.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> mine();

  Future<void> markRead(int id);
}

class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<AppNotification>> mine() async {
    final json = await _api.get('/api/notifications');
    return (json['data'] as List<dynamic>)
        .map((n) => AppNotification.fromJson(n as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> markRead(int id) => _api.post('/api/notifications/$id/read');
}
