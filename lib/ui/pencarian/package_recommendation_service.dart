import '../../services/api_client.dart';
import '../../services/plan_service.dart';

/// Paket hasil rekomendasi AI dari backend.
class WeddingPackage {
  final String id;
  final String vendorId;
  final String vendorName;
  final String name;
  final String theme;
  final String venue;
  final String location;
  final String description;
  final List<String> facilities;
  final int price;
  final int minGuests;
  final int maxGuests;
  final String imageUrl;
  final int matchScore;
  final String aiLabel;
  final List<String> reasons;

  const WeddingPackage({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.name,
    required this.theme,
    required this.venue,
    required this.location,
    required this.description,
    required this.facilities,
    required this.price,
    required this.minGuests,
    required this.maxGuests,
    required this.imageUrl,
    this.matchScore = 0,
    this.aiLabel = '',
    this.reasons = const [],
  });

  bool get isAiPick => matchScore >= 40;

  String get facilitiesSummary =>
      facilities.isNotEmpty ? facilities.join(' · ') : description;

  String get capacityLabel =>
      maxGuests > 0 ? '$minGuests–$maxGuests tamu' : 'Kapasitas fleksibel';

  /// Dari GET /plans/:id/matches
  factory WeddingPackage.fromMatch(
    Map<String, dynamic> j, {
    String assetOrigin = '',
  }) {
    final v = j['vendor'] is Map
        ? Map<String, dynamic>.from(j['vendor'] as Map)
        : <String, dynamic>{};
    num n(dynamic x) => x is num ? x : num.tryParse('$x') ?? 0;
    final raw = j['imageUrl'];
    final img = raw == null
        ? ''
        : '$raw'.startsWith('http')
        ? '$raw'
        : '$assetOrigin$raw';
    final facilities = (j['facilities'] as List? ?? [])
        .map((e) => '$e')
        .toList();
    final tags = (j['tags'] as List? ?? []).map((e) => '$e').toList();
    return WeddingPackage(
      id: '${j['id']}',
      vendorId: '${v['id'] ?? ''}',
      vendorName: '${v['storeName'] ?? 'Vendor'}',
      name: '${j['name'] ?? 'Paket Pernikahan'}',
      theme: tags.isNotEmpty ? tags.first : '${j['concept'] ?? '-'}',
      venue: '${j['concept'] ?? '-'}',
      location: '${v['city'] ?? '-'}',
      description: '${j['description'] ?? facilities.join(' · ')}',
      facilities: facilities,
      price: n(j['price']).toInt(),
      minGuests: n(j['minGuests']).toInt(),
      maxGuests: n(j['maxGuests']).toInt(),
      imageUrl: img,
      matchScore: n(j['matchScore']).toInt(),
      aiLabel: '${j['label'] ?? 'Recommendation by AI'}',
      reasons: (j['reasons'] as List? ?? []).map((e) => '$e').toList(),
    );
  }
}

class MatchedItem {
  final String id, vendorId, vendorName, name, description;
  final String category, location, unit, aiLabel;
  final int price, matchScore;
  final List<String> reasons;

  const MatchedItem({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.name,
    required this.description,
    required this.category,
    required this.location,
    required this.unit,
    required this.price,
    required this.matchScore,
    required this.aiLabel,
    required this.reasons,
  });

  bool get isAiPick => matchScore >= 40;

  factory MatchedItem.fromJson(Map<String, dynamic> j) {
    Map<String, dynamic> m(dynamic x) =>
        x is Map ? Map<String, dynamic>.from(x) : <String, dynamic>{};
    num n(dynamic x) => x is num ? x : num.tryParse('$x') ?? 0;
    final v = m(j['vendor']);
    final c = m(j['category']);
    return MatchedItem(
      id: '${j['id']}',
      vendorId: '${v['id'] ?? ''}',
      vendorName: '${v['storeName'] ?? 'Vendor'}',
      name: '${j['name'] ?? 'Layanan'}',
      description: j['description'] == null ? '' : '${j['description']}',
      category: '${c['name'] ?? '-'}',
      location: '${v['city'] ?? '-'}',
      unit: j['unit'] == null ? '' : '${j['unit']}',
      price: n(j['price']).toInt(),
      matchScore: n(j['matchScore']).toInt(),
      aiLabel: '${j['label'] ?? 'Recommendation by AI'}',
      reasons: (j['reasons'] as List? ?? []).map((e) => '$e').toList(),
    );
  }
}

class BrowseResult {
  final bool hasDream;
  final int budget;
  final List<WeddingPackage> aiPackages;
  final List<MatchedItem> aiItems;
  final List<WeddingPackage> allPackages;
  final List<MatchedItem> allItems;

  const BrowseResult({
    required this.hasDream,
    required this.budget,
    required this.aiPackages,
    required this.aiItems,
    required this.allPackages,
    required this.allItems,
  });
}

class PackageRecommendationService {
  const PackageRecommendationService();

  /// Dipanggil saat halaman Pencarian dibuka (tanpa input apa pun).
  /// - Rekomendasi AI: hanya kalau impian sudah diisi di Rencana (anggaran > 0 + tema),
  ///   difilter anggaran + skor minimum bawaan backend.
  /// - Semua paket/layanan: tanpa filter anggaran.
  Future<BrowseResult> load() async {
    final plan = await PlanService.current();
    final planId = plan != null
        ? '${plan['id']}'
        : await PlanService.ensurePlanId();
    final budget = (num.tryParse('${plan?['totalBudget']}') ?? 0).toInt();
    final theme = '${plan?['dreamTheme'] ?? ''}';
    final hasDream = budget > 0 && theme.isNotEmpty;

    const empty = <Map<String, dynamic>>[];
    final res = await Future.wait([
      hasDream
          ? PlanService.matchesRaw(planId, limit: 6, type: 'package')
          : Future.value(empty),
      hasDream
          ? PlanService.matchesRaw(planId, limit: 6, type: 'item')
          : Future.value(empty),
      PlanService.matchesRaw(
        planId,
        limit: 30,
        type: 'package',
        minScore: 0,
        ignoreBudget: true,
      ),
      PlanService.matchesRaw(
        planId,
        limit: 30,
        type: 'item',
        minScore: 0,
        ignoreBudget: true,
      ),
    ]);

    final origin = ApiClient.baseUrl.replaceFirst('/api/v1', '');
    List<WeddingPackage> pk(List<Map<String, dynamic>> l) =>
        l.map((e) => WeddingPackage.fromMatch(e, assetOrigin: origin)).toList();
    List<MatchedItem> it(List<Map<String, dynamic>> l) =>
        l.map(MatchedItem.fromJson).toList();

    return BrowseResult(
      hasDream: hasDream,
      budget: budget,
      aiPackages: pk(res[0]),
      aiItems: it(res[1]),
      allPackages: pk(res[2]),
      allItems: it(res[3]),
    );
  }
}
