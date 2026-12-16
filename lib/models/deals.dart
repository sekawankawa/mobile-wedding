import 'json.dart';

class Deal {
  final String id, code, status, eventDate, vendorName, category;
  final num amount;
  final String? rejectReason;

  Deal.fromJson(Map<String, dynamic> j)
    : id = '${j['id']}',
      code = '${j['bookingCode'] ?? '-'}',
      status = '${j['status']}',
      eventDate = '${j['eventDate']}'.split('T').first,
      vendorName = '${asMap(j['vendor'])['storeName'] ?? '-'}',
      category = '${asMap(asMap(j['planNeed'])['category'])['name'] ?? ''}',
      amount = asNum(j['amount']),
      rejectReason = j['rejectReason']?.toString();
}
