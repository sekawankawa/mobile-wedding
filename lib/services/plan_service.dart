import '../models/json.dart';
import '../models/matched_package.dart';
import 'api_client.dart';
import 'session.dart';

class PlanService {
  static Future<Map<String, dynamic>?> current() async {
    final list = asList(await ApiClient.get('/plans'));
    if (list.isEmpty) return null;
    await Session.savePlanId('${list.first['id']}');
    return list.first;
  }

  /// 4 input utama + catatan opsional → disimpan di rencana, dibaca oleh AI.
  static Future<String> saveDream({
    required num budget,
    required int guests,
    required String venue,
    required String theme,
    String notes = '',
  }) async {
    final body = {
      'totalBudget': budget,
      'guestCount': guests,
      'venueType': venue,
      'dreamTheme': theme,
      'dreamNotes': notes,
    };
    final id = await Session.getPlanId();
    final res = id != null
        ? await ApiClient.patch('/plans/$id', body: body)
        : await ApiClient.post(
            '/plans',
            body: {'title': 'Rencana Pernikahan', ...body},
          );
    final pid = '${asMap(res)['id']}';
    await Session.savePlanId(pid);
    return pid;
  }

  static Future<List<Map<String, dynamic>>> matchesRaw(
    String planId, {
    int limit = 10,
  }) async =>
      asList(await ApiClient.get('/plans/$planId/matches?limit=$limit'));

  static Future<List<MatchedPackage>> matches(
    String planId, {
    int limit = 5,
  }) async => (await matchesRaw(
    planId,
    limit: limit,
  )).map(MatchedPackage.fromJson).toList();
}
