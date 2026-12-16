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

  /// Kebutuhan rencana yang belum disepakati, kategori venue diutamakan.
  static Future<String> _needId() async {
    final needs = asList(await ApiClient.get('/plans/${await planId()}/needs'))
        .where(
          (n) =>
              n['status'] != 'disepakati' && n['status'] != 'bukti_terunggah',
        )
        .toList();
    if (needs.isEmpty)
      throw ApiException('Tidak ada kebutuhan rencana yang tersedia', 0);
    final venue = needs.where(
      (n) => '${asMap(n['category'])['name']}'.toLowerCase().contains('venue'),
    );
    return '${(venue.isEmpty ? needs : venue).first['id']}';
  }

  static Future<void> create(Map<String, dynamic> body) async =>
      ApiClient.post('/deals', body: {...body, 'planNeedId': await _needId()});

  static Future<List<Deal>> list() async =>
      asList(await ApiClient.get('/deals?limit=50'))
          .map(Deal.fromJson)
          .toList();

  static Future<void> cancel(String id) async =>
      ApiClient.patch('/deals/$id/cancel');

  static Future<void> reschedule(String id, String date) async =>
      ApiClient.patch('/deals/$id/reschedule', body: {'eventDate': date});
}
