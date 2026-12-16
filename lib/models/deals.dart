import 'json.dart';

class Deal {
  final String id, code, status, eventDate, vendorName, category;
  final num amount;
  final String? rejectReason;
  final String planNeedId, planId, groom, bride, whatsapp, city, address;
  final String? email, notes, confirmDeadline;
  final int guests;

  Deal.fromJson(Map<String, dynamic> j)
    : id = '${j['id']}',
      code = '${j['bookingCode'] ?? '-'}',
      status = '${j['status']}',
      eventDate = '${j['eventDate']}'.split('T').first,
      vendorName = '${asMap(j['vendor'])['storeName'] ?? '-'}',
      category = '${asMap(asMap(j['planNeed'])['category'])['name'] ?? ''}',
      amount = asNum(j['amount']),
      rejectReason = asStr(j['rejectReason']),
      planNeedId = '${j['planNeedId'] ?? ''}',
      planId = '${asMap(j['planNeed'])['planId'] ?? ''}',
      groom = '${j['groomName'] ?? '-'}',
      bride = '${j['brideName'] ?? '-'}',
      whatsapp = '${j['whatsapp'] ?? '-'}',
      email = asStr(j['contactEmail']),
      guests = asNum(j['guestCount']).toInt(),
      city = '${j['city'] ?? '-'}',
      address = '${j['addressLine'] ?? '-'}',
      notes = asStr(j['notes']),
      confirmDeadline = asStr(j['confirmDeadline']);

  String get statusLabel =>
      const {
        'pending': 'Menunggu vendor',
        'accepted': 'Disetujui, menunggu pembayaran',
        'confirmed': 'Terkonfirmasi',
        'rejected': 'Ditolak',
        'cancelled': 'Dibatalkan',
      }[status] ??
      status;

  bool get canPay => status == 'accepted';
  bool get canChange => status == 'pending' || status == 'accepted';
  bool get canReview => status == 'confirmed';
}

class Receipt {
  final String id;
  final String? dealId, ocrDate, ocrRecipient, note;
  final num? amount, ocrAmount;
  final bool confirmed;
  final String validation; // pending | valid | rejected

  Receipt.fromJson(Map<String, dynamic> j)
    : id = '${j['id']}',
      dealId = asStr(j['dealId']),
      amount = j['amount'] == null ? null : asNum(j['amount']),
      ocrAmount = j['ocrAmount'] == null ? null : asNum(j['ocrAmount']),
      ocrDate = asStr(j['ocrDate']),
      ocrRecipient = asStr(j['ocrRecipient']),
      confirmed = j['isConfirmed'] == true,
      validation = '${j['validationStatus'] ?? 'pending'}',
      note = asStr(j['validationNote']);

  String get label {
    if (!confirmed) return 'Menunggu konfirmasi data';
    if (validation == 'valid') return 'Valid';
    if (validation == 'rejected') return 'Ditolak vendor';
    return 'Menunggu validasi vendor';
  }
}
