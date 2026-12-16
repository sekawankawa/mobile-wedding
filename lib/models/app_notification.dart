import 'json.dart';

class AppNotification {
  final String id, title;
  final String? body;
  final bool isRead;
  final String createdAt;
  final Map<String, dynamic> data;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    required this.data,
  });

  AppNotification.fromJson(Map<String, dynamic> j)
    : id = '${j['id']}',
      title = '${j['title'] ?? ''}',
      body = asStr(j['body']),
      isRead = j['isRead'] == true,
      createdAt = '${j['createdAt'] ?? ''}',
      data = asMap(j['data']);

  AppNotification asRead() => AppNotification(
    id: id,
    title: title,
    body: body,
    isRead: true,
    createdAt: createdAt,
    data: data,
  );
}
