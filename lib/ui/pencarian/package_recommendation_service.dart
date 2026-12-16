import '../../services/api_client.dart';
import '../../services/session.dart' as app_session;

/// Kriteria pencarian rekomendasi paket pernikahan.
class PackageSearchCriteria {
  final int budget;
  final String theme;
  final int guestCount;
  final String venue;

  const PackageSearchCriteria({
    required this.budget,
    required this.theme,
    required this.guestCount,
    required this.venue,
  });

  /// Parameter query untuk endpoint GET /recommendations di backend.
  Map<String, String> toQueryParameters({String? planId}) {
    return {
      'mode': 'package',
      if (planId != null && planId.isNotEmpty) 'planId': planId,
      'maxPrice': budget.toString(),
      'theme': theme,
      'guestCount': guestCount.toString(),
      'venue': venue,
    };
  }

  /// Payload JSON apabila integrasi backend/ML menggunakan request POST.
  Map<String, dynamic> toJson({String? planId}) {
    return {
      if (planId != null && planId.isNotEmpty) 'planId': planId,
      'budget': budget,
      'theme': theme,
      'guestCount': guestCount,
      'venue': venue,
    };
  }
}

/// Model data paket pernikahan untuk hasil rekomendasi.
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
  });

  /// Ringkasan fasilitas yang kompatibel dengan DetailLayananPage.
  String get facilitiesSummary =>
      facilities.isNotEmpty ? facilities.join(' · ') : description;

  /// Label kapasitas tamu yang mudah dibaca.
  String get capacityLabel => '$minGuests–$maxGuests tamu';

  /// Parser response JSON dari backend / model ML nantinya.
  factory WeddingPackage.fromJson(
    Map<String, dynamic> json, {
    String assetOrigin = '',
  }) {
    final vendor = json['vendor'] is Map<String, dynamic>
        ? json['vendor'] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawPrice = json['price'] ?? 0;
    final price = rawPrice is num
        ? rawPrice.toInt()
        : int.tryParse(rawPrice.toString()) ?? 0;

    final rawMinGuests = json['minGuests'] ?? 50;
    final minGuests = rawMinGuests is num
        ? rawMinGuests.toInt()
        : int.tryParse(rawMinGuests.toString()) ?? 50;

    final rawMaxGuests = json['maxGuests'] ?? json['capacity'] ?? 500;
    final maxGuests = rawMaxGuests is num
        ? rawMaxGuests.toInt()
        : int.tryParse(rawMaxGuests.toString()) ?? 500;

    final rawImage = json['imageUrl'] ?? vendor['logoUrl'];
    final imageUrl = rawImage == null
        ? ''
        : rawImage.toString().startsWith('http')
            ? rawImage.toString()
            : '$assetOrigin${rawImage.toString()}';

    final facilities = <String>[];
    if (json['facilities'] is List) {
      for (final item in json['facilities'] as List) {
        final text = item.toString().trim();
        if (text.isNotEmpty) facilities.add(text);
      }
    } else if (json['items'] is List) {
      for (final entry in (json['items'] as List).whereType<Map<String, dynamic>>()) {
        final itemName = (entry['name'] ?? '').toString().trim();
        if (itemName.isNotEmpty) facilities.add(itemName);
      }
    }

    return WeddingPackage(
      id: (json['id'] ?? '').toString(),
      vendorId: (vendor['id'] ?? json['vendorId'] ?? '').toString(),
      vendorName: (vendor['storeName'] ?? json['vendorName'] ?? 'Vendor')
          .toString(),
      name: (json['name'] ?? 'Paket Pernikahan').toString(),
      theme: (json['theme'] ?? json['concept'] ?? 'Modern').toString(),
      venue: (json['venue'] ?? json['venueType'] ?? 'Gedung').toString(),
      location: (vendor['city'] ?? json['location'] ?? '-').toString(),
      description: (json['description'] ?? facilities.join(' · ')).toString(),
      facilities: facilities,
      price: price,
      minGuests: minGuests,
      maxGuests: maxGuests,
      imageUrl: imageUrl,
    );
  }
}

/// Hasil pencarian paket disertai penanda sumber data (dummy lokal vs API).
class PackageSearchResult {
  final List<WeddingPackage> packages;
  final bool isDummyPreview;

  const PackageSearchResult({
    required this.packages,
    required this.isDummyPreview,
  });
}

/// Sumber data dummy lokal sementara untuk preview tampilan.
/// Catatan: Data ini bukan hasil prediksi model Machine Learning.
abstract final class DummyWeddingPackageData {
  static const List<WeddingPackage> packages = [
    WeddingPackage(
      id: 'pkg-01',
      vendorId: 'vnd-01',
      vendorName: 'Serasi Wedding Studio',
      name: 'Intimate Modern Home',
      theme: 'Modern',
      venue: 'Rumah',
      location: 'Jakarta Selatan',
      description:
          'Paket pernikahan modern di rumah dengan tata ruang ringkas dan elegan.',
      facilities: [
        'Dekorasi pelaminan modern',
        'Katering 100 porsi',
        'Rias & busana pengantin',
        'Dokumentasi foto & video',
      ],
      price: 38000000,
      minGuests: 30,
      maxGuests: 150,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-02',
      vendorId: 'vnd-02',
      vendorName: 'Kencana Atelier',
      name: 'Sleek Urban Ballroom',
      theme: 'Modern',
      venue: 'Gedung',
      location: 'Jakarta Pusat',
      description:
          'Konsep modern kontemporer di gedung serbaguna dengan pencahayaan artistik.',
      facilities: [
        'Sewa gedung 6 jam',
        'Dekorasi geometric modern',
        'Katering prasmanan 300 porsi',
        'MC & acoustic band',
      ],
      price: 95000000,
      minGuests: 80,
      maxGuests: 450,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-03',
      vendorId: 'vnd-03',
      vendorName: 'The Royale Wedding',
      name: 'Platinum Modern Hotel',
      theme: 'Modern',
      venue: 'Hotel',
      location: 'Bandung',
      description:
          'Resepsi hotel berbintang dengan nuansa modern mewah dan layanan lengkap.',
      facilities: [
        'Ballroom hotel bintang 4',
        'Katering buffet & stall',
        'Dekorasi floral modern',
        '2 kamar pengantin & keluarga',
      ],
      price: 145000000,
      minGuests: 80,
      maxGuests: 600,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-04',
      vendorId: 'vnd-04',
      vendorName: 'Lembayung Planner',
      name: 'Modern Garden Party',
      theme: 'Modern',
      venue: 'Outdoor',
      location: 'Bogor',
      description:
          'Pesta taman berkonsep modern dengan tenda transparan dan lampu festoon.',
      facilities: [
        'Venue taman & tenda clear',
        'Dekorasi modern clean',
        'Katering 250 porsi',
        'Sound system outdoor',
      ],
      price: 78000000,
      minGuests: 80,
      maxGuests: 300,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-05',
      vendorId: 'vnd-05',
      vendorName: 'Harmoni Wedding',
      name: 'Modern Semi-Outdoor Hybrid',
      theme: 'Modern',
      venue: 'Hybrid',
      location: 'Tangerang',
      description:
          'Akad indoor ber-AC yang berlanjut ke resepsi taman modern yang hangat.',
      facilities: [
        'Area akad indoor & resepsi taman',
        'Dekorasi modern monokrom',
        'Katering 300 porsi',
        'Tim Wedding Organizer',
      ],
      price: 88000000,
      minGuests: 100,
      maxGuests: 400,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-06',
      vendorId: 'vnd-06',
      vendorName: 'Niskala Dekor & WO',
      name: 'Minimalis Hangat di Rumah',
      theme: 'Minimalis',
      venue: 'Rumah',
      location: 'Bekasi',
      description:
          'Paket hemat bernuansa putih-sage yang rapi untuk acara keluarga di rumah.',
      facilities: [
        'Backdrop akad & pelaminan minimalis',
        'Katering 100 porsi',
        'MUA & busana akad',
        'Foto liputan seharian',
      ],
      price: 28000000,
      minGuests: 25,
      maxGuests: 150,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-07',
      vendorId: 'vnd-06',
      vendorName: 'Niskala Dekor & WO',
      name: 'Pure Minimalis Hall',
      theme: 'Minimalis',
      venue: 'Gedung',
      location: 'Depok',
      description:
          'Resepsi gedung berkonsep bersih dan simpel dengan fokus kenyamanan tamu.',
      facilities: [
        'Gedung serbaguna & kursi tamu',
        'Dekorasi minimalis pastel',
        'Katering 300 porsi',
        'Tim WO 4 kru',
      ],
      price: 68000000,
      minGuests: 100,
      maxGuests: 400,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-08',
      vendorId: 'vnd-07',
      vendorName: 'Selaras Hospitality',
      name: 'Simple Elegance Hotel',
      theme: 'Minimalis',
      venue: 'Hotel',
      location: 'Jakarta Barat',
      description:
          'Paket hotel intim dengan dekorasi minimalis modern dan sajian spesial.',
      facilities: [
        'Function hall hotel',
        'Set menu / buffet 200 tamu',
        'Dekorasi bunga segar minimalis',
        'Suite room pengantin',
      ],
      price: 110000000,
      minGuests: 80,
      maxGuests: 350,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-09',
      vendorId: 'vnd-08',
      vendorName: 'Teras Senja Organizer',
      name: 'Minimalis Courtyard',
      theme: 'Minimalis',
      venue: 'Outdoor',
      location: 'Yogyakarta',
      description:
          'Suasana taman minimalis dengan sentuhan kain linen dan pencahayaan hangat.',
      facilities: [
        'Sewa courtyard garden',
        'Dekorasi minimalis natural',
        'Katering 200 porsi',
        'Dokumentasi foto & highlight video',
      ],
      price: 55000000,
      minGuests: 50,
      maxGuests: 250,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-10',
      vendorId: 'vnd-08',
      vendorName: 'Teras Senja Organizer',
      name: 'Minimalis Glasshouse Hybrid',
      theme: 'Minimalis',
      venue: 'Hybrid',
      location: 'Bandung',
      description:
          'Kombinasi rumah kaca dan taman terbuka dengan estetika minimalis.',
      facilities: [
        'Venue glasshouse & taman',
        'Dekorasi minimalis putih',
        'Katering 250 porsi',
        'Sound & lighting paket lengkap',
      ],
      price: 75000000,
      minGuests: 80,
      maxGuests: 300,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-11',
      vendorId: 'vnd-09',
      vendorName: 'Sari Budaya Wedding',
      name: 'Adat Nusantara di Rumah',
      theme: 'Tradisional',
      venue: 'Rumah',
      location: 'Solo',
      description:
          'Rangkaian prosesi adat lengkap dan dekorasi gebyok klasik di kediaman.',
      facilities: [
        'Pelaminan gebyok tradisional',
        'Rias & busana adat pengantin + orang tua',
        'Katering tradisional 150 porsi',
        'MC adat & gamelan pengiring',
      ],
      price: 45000000,
      minGuests: 50,
      maxGuests: 200,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-12',
      vendorId: 'vnd-09',
      vendorName: 'Sari Budaya Wedding',
      name: 'Agung Tradisional Gedung',
      theme: 'Tradisional',
      venue: 'Gedung',
      location: 'Semarang',
      description:
          'Paket pernikahan adat megah di gedung untuk menjamu keluarga besar.',
      facilities: [
        'Gedung kapasitas besar',
        'Dekorasi adat full bunga segar',
        'Katering 500 porsi + gubukan',
        'Tim WO & cucuk lampah',
      ],
      price: 120000000,
      minGuests: 100,
      maxGuests: 800,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-13',
      vendorId: 'vnd-10',
      vendorName: 'Kraton Heritage EO',
      name: 'Royal Tradisional Hotel',
      theme: 'Tradisional',
      venue: 'Hotel',
      location: 'Surabaya',
      description:
          'Perpaduan prosesi adat khidmat dengan kenyamanan ballroom hotel berbintang.',
      facilities: [
        'Ballroom hotel mewah',
        'Dekorasi adat premium',
        'Katering hotel 400 porsi',
        'Busana adat & tim pengiring',
      ],
      price: 165000000,
      minGuests: 80,
      maxGuests: 600,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-14',
      vendorId: 'vnd-10',
      vendorName: 'Kraton Heritage EO',
      name: 'Pendopo & Taman Tradisional',
      theme: 'Tradisional',
      venue: 'Outdoor',
      location: 'Yogyakarta',
      description:
          'Nuansa pendopo terbuka dan halaman asri untuk prosesi adat yang sakral.',
      facilities: [
        'Area pendopo & taman',
        'Dekorasi janur & gebyok',
        'Katering nusantara 300 porsi',
        'Dokumentasi lengkap',
      ],
      price: 82000000,
      minGuests: 100,
      maxGuests: 400,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-15',
      vendorId: 'vnd-11',
      vendorName: 'Mahligai Nusantara',
      name: 'Tradisional Joglo Hybrid',
      theme: 'Tradisional',
      venue: 'Hybrid',
      location: 'Jakarta Timur',
      description:
          'Akad di pendopo tertutup dan ramah tamah di halaman taman yang sejuk.',
      facilities: [
        'Joglo indoor & taman resepsi',
        'Rias adat & paes/suntiang',
        'Katering 350 porsi',
        'MC & tim WO 6 orang',
      ],
      price: 98000000,
      minGuests: 100,
      maxGuests: 450,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-16',
      vendorId: 'vnd-12',
      vendorName: 'Kayu & Bunga Studio',
      name: 'Warm Rustic Home',
      theme: 'Rustic',
      venue: 'Rumah',
      location: 'Bandung',
      description:
          'Dekorasi kayu alami dan bunga kering estetik untuk resepsi akrab di rumah.',
      facilities: [
        'Dekorasi rustic kayu & pampas',
        'Katering 120 porsi',
        'MUA natural & attire',
        'Foto candid & album cetak',
      ],
      price: 36000000,
      minGuests: 30,
      maxGuests: 160,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-17',
      vendorId: 'vnd-12',
      vendorName: 'Kayu & Bunga Studio',
      name: 'Rustic Barn Hall',
      theme: 'Rustic',
      venue: 'Gedung',
      location: 'Tangerang Selatan',
      description:
          'Sentuhan rustic hangat dengan fairy light di dalam aula berplafon tinggi.',
      facilities: [
        'Sewa aula & tata cahaya hangat',
        'Dekorasi rustic floral',
        'Katering 300 porsi',
        'Live acoustic music',
      ],
      price: 84000000,
      minGuests: 100,
      maxGuests: 400,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-18',
      vendorId: 'vnd-13',
      vendorName: 'Timberline Events',
      name: 'Rustic Boutique Hotel',
      theme: 'Rustic',
      venue: 'Hotel',
      location: 'Malang',
      description:
          'Konsep rustic chic di boutique hotel dengan dekorasi kayu dan daun eukaliptus.',
      facilities: [
        'Venue boutique hotel',
        'Dekorasi rustic premium',
        'Katering 250 porsi',
        'Kamar menginap pengantin',
      ],
      price: 105000000,
      minGuests: 80,
      maxGuests: 350,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-19',
      vendorId: 'vnd-13',
      vendorName: 'Timberline Events',
      name: 'Pine Forest Rustic',
      theme: 'Rustic',
      venue: 'Outdoor',
      location: 'Lembang',
      description:
          'Pernikahan outdoor bernuansa hutan pinus dengan meja panjang dan lampu gantung.',
      facilities: [
        'Venue taman pinus outdoor',
        'Dekorasi kayu & lampu gantung',
        'Katering 250 porsi',
        'Tenda cadangan cuaca',
      ],
      price: 72000000,
      minGuests: 60,
      maxGuests: 300,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-20',
      vendorId: 'vnd-14',
      vendorName: 'Botanica Planner',
      name: 'Rustic Villa Hybrid',
      theme: 'Rustic',
      venue: 'Hybrid',
      location: 'Puncak',
      description:
          'Perpaduan ruang vila bergaya kayu dan halaman rumput luas untuk tamu.',
      facilities: [
        'Area vila indoor & garden',
        'Dekorasi rustic botanical',
        'Katering 220 porsi',
        'Tim WO & dokumentasi',
      ],
      price: 79000000,
      minGuests: 70,
      maxGuests: 280,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-21',
      vendorId: 'vnd-15',
      vendorName: 'Aurelia Classic',
      name: 'Classic Intimate Residence',
      theme: 'Classic',
      venue: 'Rumah',
      location: 'Jakarta Selatan',
      description:
          'Gaya klasik abadi dengan palet ivory-gold yang anggun untuk acara di rumah.',
      facilities: [
        'Pelaminan klasik ivory',
        'Katering 150 porsi',
        'Rias & gaun/jas klasik',
        'Foto & video cinematic',
      ],
      price: 48000000,
      minGuests: 40,
      maxGuests: 180,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-22',
      vendorId: 'vnd-15',
      vendorName: 'Aurelia Classic',
      name: 'Timeless Classic Ballroom',
      theme: 'Classic',
      venue: 'Gedung',
      location: 'Jakarta Pusat',
      description:
          'Resepsi klasik mewah dengan chandelier dan rangkaian mawar putih.',
      facilities: [
        'Gedung bergaya klasik',
        'Dekorasi chandelier & floral klasik',
        'Katering 500 porsi',
        'String quartet & MC',
      ],
      price: 135000000,
      minGuests: 100,
      maxGuests: 700,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-23',
      vendorId: 'vnd-03',
      vendorName: 'The Royale Wedding',
      name: 'Grand Classic Hotel',
      theme: 'Classic',
      venue: 'Hotel',
      location: 'Jakarta Selatan',
      description:
          'Paket hotel bintang lima dengan estetika klasik romantis dan layanan VIP.',
      facilities: [
        'Grand ballroom hotel',
        'Katering internasional 400 porsi',
        'Dekorasi klasik full bloom',
        'Honeymoon suite & valet tamu',
      ],
      price: 185000000,
      minGuests: 80,
      maxGuests: 600,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-24',
      vendorId: 'vnd-16',
      vendorName: 'Veranda Elegance',
      name: 'Classic Garden Pavilion',
      theme: 'Classic',
      venue: 'Outdoor',
      location: 'Bogor',
      description:
          'Taman klasik dengan gazebo pilar putih yang romantis di sore hari.',
      facilities: [
        'Venue taman & gazebo klasik',
        'Dekorasi floral pastel',
        'Katering 250 porsi',
        'Sound system & lighting',
      ],
      price: 92000000,
      minGuests: 80,
      maxGuests: 350,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-25',
      vendorId: 'vnd-16',
      vendorName: 'Veranda Elegance',
      name: 'Classic Mansion Hybrid',
      theme: 'Classic',
      venue: 'Hybrid',
      location: 'Bandung',
      description:
          'Resepsi di mansion klasik dengan area foyer indoor dan halaman teras.',
      facilities: [
        'Mansion indoor & outdoor terrace',
        'Dekorasi klasik ivory-rose',
        'Katering 300 porsi',
        'Tim WO profesional',
      ],
      price: 115000000,
      minGuests: 100,
      maxGuests: 400,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-26',
      vendorId: 'vnd-17',
      vendorName: 'Taman Asri Wedding',
      name: 'Outdoor Halaman Rumah',
      theme: 'Outdoor',
      venue: 'Rumah',
      location: 'Tangerang',
      description:
          'Memanfaatkan halaman rumah menjadi taman pesta yang segar dan ramah tamu.',
      facilities: [
        'Tenda taman & dekorasi outdoor',
        'Katering 120 porsi',
        'MUA & busana resepsi',
        'Dokumentasi foto',
      ],
      price: 34000000,
      minGuests: 30,
      maxGuests: 150,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-27',
      vendorId: 'vnd-17',
      vendorName: 'Taman Asri Wedding',
      name: 'Open-Air Hall & Terrace',
      theme: 'Outdoor',
      venue: 'Gedung',
      location: 'Bekasi',
      description:
          'Gedung berkonsep terbuka dengan sirkulasi udara alami dan nuansa taman.',
      facilities: [
        'Aula semi-terbuka',
        'Dekorasi taman hijau',
        'Katering 300 porsi',
        'Sound system & MC',
      ],
      price: 74000000,
      minGuests: 100,
      maxGuests: 400,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-28',
      vendorId: 'vnd-18',
      vendorName: 'Horizon Resort EO',
      name: 'Poolside & Garden Hotel',
      theme: 'Outdoor',
      venue: 'Hotel',
      location: 'Bali / Jakarta',
      description:
          'Resepsi di tepi kolam dan taman hotel dengan pemandangan senja.',
      facilities: [
        'Area poolside & garden hotel',
        'Dekorasi tropical outdoor',
        'Katering hotel 250 porsi',
        'Kamar pengantin & lighting',
      ],
      price: 125000000,
      minGuests: 80,
      maxGuests: 350,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-29',
      vendorId: 'vnd-18',
      vendorName: 'Horizon Resort EO',
      name: 'Sunset Lawn Outdoor',
      theme: 'Outdoor',
      venue: 'Outdoor',
      location: 'Sentul',
      description:
          'Hamparan rumput terbuka dengan panorama bukit dan dekorasi bunga segar.',
      facilities: [
        'Venue lapangan rumput luas',
        'Dekorasi outdoor arch & aisle',
        'Katering 300 porsi',
        'Acoustic band & tenda cadangan',
      ],
      price: 86000000,
      minGuests: 80,
      maxGuests: 450,
      imageUrl: '',
    ),
    WeddingPackage(
      id: 'pkg-30',
      vendorId: 'vnd-14',
      vendorName: 'Botanica Planner',
      name: 'Botanical Canopy Hybrid',
      theme: 'Outdoor',
      venue: 'Hybrid',
      location: 'Bogor',
      description:
          'Konsep taman terbuka berkanopi dengan ruang transit indoor yang nyaman.',
      facilities: [
        'Taman terbuka & ruang indoor',
        'Dekorasi botanical segar',
        'Katering 280 porsi',
        'WO & dokumentasi lengkap',
      ],
      price: 92000000,
      minGuests: 80,
      maxGuests: 380,
      imageUrl: '',
    ),
  ];
}

/// Service rekomendasi paket pernikahan.
/// Memisahkan sumber data dummy lokal dari proses pemanggilan API backend/ML.
class PackageRecommendationService {
  const PackageRecommendationService({this.useDummyData = true});

  /// Ubah menjadi `false` ketika endpoint backend & model ML sudah siap.
  final bool useDummyData;

  Future<PackageSearchResult> searchRecommendations(
    PackageSearchCriteria criteria,
  ) async {
    if (useDummyData) {
      return _searchDummyPackages(criteria);
    }
    return fetchRecommendationsFromApi(criteria);
  }

  /// Filter lokal sementara untuk preview tampilan (bukan output model ML).
  PackageSearchResult _searchDummyPackages(PackageSearchCriteria criteria) {
    final matched = DummyWeddingPackageData.packages.where((package) {
      final withinBudget = package.price <= criteria.budget;
      final matchesTheme =
          package.theme.toLowerCase() == criteria.theme.toLowerCase();
      final matchesVenue =
          package.venue.toLowerCase() == criteria.venue.toLowerCase();
      final fitsGuests = criteria.guestCount >= package.minGuests &&
          criteria.guestCount <= package.maxGuests;

      return withinBudget && matchesTheme && matchesVenue && fitsGuests;
    }).toList()
      ..sort((a, b) => b.price.compareTo(a.price));

    return PackageSearchResult(
      packages: matched,
      isDummyPreview: true,
    );
  }

  /// Pemanggilan API backend yang sudah disiapkan untuk integrasi ML selanjutnya.
  Future<PackageSearchResult> fetchRecommendationsFromApi(
    PackageSearchCriteria criteria,
  ) async {
    final planId = await app_session.Session.getPlanId();
    final params = criteria.toQueryParameters(planId: planId);
    final query = params.entries
        .map(
          (entry) =>
              '${Uri.encodeQueryComponent(entry.key)}=${Uri.encodeQueryComponent(entry.value)}',
        )
        .join('&');

    final response = await ApiClient.get('/recommendations?$query');
    final List<dynamic> rawItems;
    if (response is List) {
      rawItems = response;
    } else if (response is Map<String, dynamic> && response['data'] is List) {
      rawItems = response['data'] as List<dynamic>;
    } else {
      rawItems = const [];
    }

    final origin = ApiClient.baseUrl.replaceFirst('/api/v1', '');
    final packages = rawItems
        .whereType<Map<String, dynamic>>()
        .map((item) => WeddingPackage.fromJson(item, assetOrigin: origin))
        .toList();

    return PackageSearchResult(
      packages: packages,
      isDummyPreview: false,
    );
  }
}
