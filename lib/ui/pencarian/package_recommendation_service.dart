import '../../services/api_client.dart';
import '../../services/plan_service.dart';

/// Kriteria pencarian: 4 input utama + catatan opsional.
class PackageSearchCriteria {
  final int budget;
  final String theme;
  final int guestCount;
  final String venue;
  final String notes;

  const PackageSearchCriteria({
    required this.budget,
    required this.theme,
    required this.guestCount,
    required this.venue,
    this.notes = '',
  });
}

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

class PackageRecommendationService {
  const PackageRecommendationService();

  /// 1) simpan 4 input ke rencana, 2) ambil paket yang sudah diskor AI backend.
  Future<List<WeddingPackage>> searchRecommendations(
    PackageSearchCriteria c,
  ) async {
    final planId = await PlanService.saveDream(
      budget: c.budget,
      guests: c.guestCount,
      venue: c.venue,
      theme: c.theme,
      notes: c.notes,
    );
    final raw = await PlanService.matchesRaw(planId, limit: 20);
    final origin = ApiClient.baseUrl.replaceFirst('/api/v1', '');
    return raw
        .map((e) => WeddingPackage.fromMatch(e, assetOrigin: origin))
        .toList();
  }
}
