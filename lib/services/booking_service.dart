import 'package:image_picker/image_picker.dart';

import 'api_client.dart';
import 'auth_service.dart';
import 'session.dart';

class BookingService {
  static Future<String> _planId() async {
    // sama seperti DealService: kalau plan belum tersimpan di sesi, sinkronkan dari server
    final id = await Session.getPlanId() ?? await AuthService.syncActivePlan();
    if (id == null || id.isEmpty) {
      throw ApiException('Buat rencana pernikahan dulu.', 400);
    }
    return id;
  }

  /// Cari kebutuhan rencana sesuai kategori vendor; kalau belum ada, dibuat otomatis.
  static Future<String> _planNeedId(String planId, String packageId) async {
    final pkg = await ApiClient.get('/recommendations/packages/$packageId');
    final vendor = pkg is Map ? pkg['vendor'] : null;
    final categoryId = vendor is Map ? vendor['categoryId']?.toString() : null;
    if (categoryId == null) {
      throw ApiException('Kategori vendor tidak ditemukan.', 404);
    }

    final needs = await ApiClient.get('/plans/$planId/needs');
    if (needs is List) {
      for (final n in needs) {
        if (n is Map && n['categoryId']?.toString() == categoryId) {
          return n['id'].toString();
        }
      }
    }
    final created = await ApiClient.post(
      '/plans/$planId/needs',
      body: {'categoryId': categoryId},
    );
    return (created as Map)['id'].toString();
  }

  /// Mengembalikan id deal/booking.
  static Future<String> createBooking({
    required String packageId,
    required String eventDate, // yyyy-MM-dd
    required String groomName,
    required String brideName,
    required String whatsapp,
    String? contactEmail,
    required int guestCount,
    required String province,
    required String city,
    required String district,
    required String addressLine,
    String? addressDetail,
    String? notes,
  }) async {
    final planId = await _planId();
    final planNeedId = await _planNeedId(planId, packageId);
    final res = await ApiClient.post('/deals', body: {
      'planNeedId': planNeedId,
      'packageId': packageId,
      'eventDate': eventDate,
      'groomName': groomName,
      'brideName': brideName,
      'whatsapp': whatsapp,
      if (contactEmail != null && contactEmail.isNotEmpty)
        'contactEmail': contactEmail,
      'guestCount': guestCount,
      'province': province,
      'city': city,
      'district': district,
      'addressLine': addressLine,
      if (addressDetail != null && addressDetail.isNotEmpty)
        'addressDetail': addressDetail,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return (res as Map)['id'].toString();
  }

  static Future<List<dynamic>> list() async {
    final res = await ApiClient.get('/bookings?planId=${await _planId()}');
    return res is List ? res : <dynamic>[];
  }

  static Future<Map<String, dynamic>> detail(String id) async =>
      Map<String, dynamic>.from(await ApiClient.get('/bookings/$id') as Map);

  /// Kirim bukti transfer (multipart, field `file`). Mengembalikan detail booking terbaru.
  static Future<Map<String, dynamic>> uploadPaymentProof(
    String bookingId,
    XFile file,
  ) async {
    final res = await ApiClient.uploadFile(
      '/bookings/$bookingId/payment-proof',
      file: file,
    );
    return res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{};
  }

  /// Ajukan tanggal baru setelah tanggal ditolak vendor.
  static Future<void> reschedule(String dealId, String isoDate) async {
    await ApiClient.patch('/deals/$dealId/reschedule', body: {'eventDate': isoDate});
  }

  /// 1500000 / "1500000.00" -> "Rp1.500.000"
  static String rupiah(dynamic value) {
    final n = num.tryParse(value?.toString() ?? '');
    if (n == null) return '-';
    final digits = n.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return 'Rp$buf';
  }
}