import 'package:image_picker/image_picker.dart';

import '../models/deals.dart';
import '../models/json.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'session.dart';

class DealService {
  static Future<String> planId() async {
    final id = await Session.getPlanId() ?? await AuthService.syncActivePlan();
    if (id == null) throw ApiException('Buat rencana pernikahan dulu', 0);
    return id;
  }

  /// Kebutuhan yang belum disepakati (venue diutamakan). Kalau semuanya penuh, buat baru.
  static Future<String> _needId() async {
    final pid = await planId();
    final all = asList(await ApiClient.get('/plans/$pid/needs'));
    final open = all
        .where(
          (n) =>
              n['status'] != 'disepakati' && n['status'] != 'bukti_terunggah',
        )
        .toList();
    if (open.isNotEmpty) {
      final venue = open.where(
        (n) =>
            '${asMap(n['category'])['name']}'.toLowerCase().contains('venue'),
      );
      return '${(venue.isEmpty ? open : venue).first['id']}';
    }
    final cats = asList(await ApiClient.get('/service-categories'));
    if (cats.isEmpty) throw ApiException('Kategori layanan belum tersedia', 0);
    final used = all.map((n) => '${n['categoryId']}').toSet();
    final free = cats.firstWhere(
      (c) => !used.contains('${c['id']}'),
      orElse: () => cats.first,
    );
    final created = await ApiClient.post(
      '/plans/$pid/needs',
      body: {'categoryId': '${free['id']}'},
    );
    return '${asMap(created)['id']}';
  }

  static Future<Deal> create(Map<String, dynamic> body) async {
    final res = await ApiClient.post(
      '/deals',
      body: {...body, 'planNeedId': await _needId()},
    );
    return get('${asMap(res)['id']}');
  }

  static Future<List<Deal>> list() async =>
      asList(await ApiClient.get('/deals?limit=50'))
          .map(Deal.fromJson)
          .toList();

  static Future<Deal> get(String id) async =>
      Deal.fromJson(asMap(await ApiClient.get('/deals/$id')));

  static Future<void> cancel(String id) async =>
      ApiClient.patch('/deals/$id/cancel', body: {});

  static Future<void> reschedule(String id, String date) async =>
      ApiClient.patch('/deals/$id/reschedule', body: {'eventDate': date});

  // ---- bukti pembayaran
  static Future<List<Receipt>> receipts(Deal d) async {
    if (d.planId.isEmpty) return [];
    final res = await ApiClient.get('/documents/receipts?planId=${d.planId}');
    return asList(res)
        .map(Receipt.fromJson)
        .where((r) => r.dealId == d.id)
        .toList();
  }

  static Future<Receipt> uploadReceipt(Deal d, XFile file) async {
    final res = await ApiClient.uploadFile(
      '/documents/receipts',
      file: file,
      fields: {'planNeedId': d.planNeedId, 'dealId': d.id},
    );
    return Receipt.fromJson(asMap(res));
  }

  static Future<void> confirmReceipt(
    String id, {
    required num amount,
    required DateTime date,
    required String recipient,
  }) async => ApiClient.patch(
    '/documents/receipts/$id/confirm',
    body: {
      'amount': amount,
      'transactionDate': isoDate(date),
      'recipientName': recipient,
    },
  );

  // ---- ulasan
  static Future<void> review(String dealId, int rating, String comment) async =>
      ApiClient.post(
        '/reviews',
        body: {
          'dealId': dealId,
          'rating': rating,
          if (comment.trim().isNotEmpty) 'comment': comment.trim(),
        },
      );
}
