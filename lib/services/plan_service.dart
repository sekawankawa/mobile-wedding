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

  static Future<String> ensurePlanId() async {
    final cached = await Session.getPlanId();
    if (cached != null && cached.isNotEmpty) return cached;
    final cur = await current();
    if (cur != null) return '${cur['id']}';
    final res = await ApiClient.post(
      '/plans',
      body: {'title': 'Rencana Pernikahan'},
    );
    final pid = '${asMap(res)['id']}';
    await Session.savePlanId(pid);
    return pid;
  }

  static Future<List<Map<String, dynamic>>> matchesRaw(
    String planId, {
    int limit = 10,
    String type = 'package', // 'package' | 'item'
    int? minScore,
    bool ignoreBudget = false,
  }) async {
    final q = <String>[
      'limit=$limit',
      'type=$type',
      if (minScore != null) 'minScore=$minScore',
      if (ignoreBudget) 'ignoreBudget=true',
    ].join('&');
    return asList(await ApiClient.get('/plans/$planId/matches?$q'));
  }

  static Future<List<MatchedPackage>> matches(
    String planId, {
    int limit = 5,
  }) async => (await matchesRaw(
    planId,
    limit: limit,
  )).map(MatchedPackage.fromJson).toList();
}
