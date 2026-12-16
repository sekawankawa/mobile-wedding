import '../models/app_notification.dart';
import '../models/json.dart';
import 'api_client.dart';

class NotificationService {
  static Future<List<AppNotification>> list() async =>
      asList(await ApiClient.get('/notifications?page=1&limit=50'))
          .map(AppNotification.fromJson)
          .toList();

  static Future<void> markRead(String id) =>
      ApiClient.patch('/notifications/$id/read', body: {});
  static Future<void> markAllRead() =>
      ApiClient.patch('/notifications/read-all', body: {});
}
