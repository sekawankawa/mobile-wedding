Map<String, dynamic> asMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : {};
List<Map<String, dynamic>> asList(dynamic v) {
  final raw = v is Map ? (v['data'] ?? v['items'] ?? []) : v;
  return raw is List ? raw.map(asMap).toList() : [];
}

num asNum(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;
String rupiah(num v) =>
    'Rp${v.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')}';
