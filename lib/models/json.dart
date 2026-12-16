import 'package:intl/intl.dart';

import '../services/api_client.dart';

Map<String, dynamic> asMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : {};

List<Map<String, dynamic>> asList(dynamic v) {
  final raw = v is Map ? (v['data'] ?? v['items'] ?? []) : v;
  return raw is List ? raw.map(asMap).toList() : [];
}

num asNum(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;

String rupiah(num v) =>
    'Rp${v.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')}';

String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// "2026-12-20" atau ISO lengkap -> "20 Desember 2026"
String tanggalId(String? iso) {
  final d = DateTime.tryParse(iso ?? '');
  return d == null
      ? '-'
      : DateFormat('d MMMM yyyy', 'id_ID').format(d.toLocal());
}

String? asStr(dynamic v) {
  final s = v?.toString();
  return (s == null || s.isEmpty || s == 'null') ? null : s;
}

String assetUrl(dynamic raw) {
  final s = asStr(raw);
  if (s == null) return '';
  return s.startsWith('http')
      ? s
      : '${ApiClient.baseUrl.replaceFirst('/api/v1', '')}$s';
}
