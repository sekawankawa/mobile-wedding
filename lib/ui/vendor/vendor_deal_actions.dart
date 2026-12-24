import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/session.dart';

/// Aksi vendor untuk satu booking (deal), dipakai di bottom sheet detail booking:
/// - pending   : Terima / Tolak tanggal   -> PATCH /deals/:id/respond
/// - accepted  : lihat bukti bayar, Valid / Tolak -> PATCH /documents/vendor/receipts/:id/validate
/// - confirmed : bukti bayar (hanya lihat)
class VendorDealActions extends StatefulWidget {
  final String dealId;
  final String statusCode; // pending | accepted | confirmed | rejected | cancelled
  final VoidCallback onChanged;

  const VendorDealActions({
    super.key,
    required this.dealId,
    required this.statusCode,
    required this.onChanged,
  });

  @override
  State<VendorDealActions> createState() => _VendorDealActionsState();
}

class _VendorDealActionsState extends State<VendorDealActions> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF493B38);
  static const Color _hint = Color(0xFF9A8985);
  static const Color _green = Color(0xFF638B70);

  bool _loadingReceipt = false;
  bool _busy = false;
  String? _error;
  String? _token;
  Map<String, dynamic>? _receipt;

  bool get _showReceipt =>
      widget.statusCode == 'accepted' || widget.statusCode == 'confirmed';

  @override
  void initState() {
    super.initState();
    if (_showReceipt) _loadReceipt();
  }

  Future<void> _loadReceipt() async {
    setState(() {
      _loadingReceipt = true;
      _error = null;
    });
    try {
      final res = await ApiClient.get('/documents/vendor/receipts');
      final token = await Session.getAccessToken();
      Map<String, dynamic>? found;
      if (res is List) {
        // Backend mengurutkan terbaru dulu, jadi yang pertama cocok = bukti terbaru.
        for (final r in res) {
          if (r is Map && r['dealId']?.toString() == widget.dealId) {
            found = Map<String, dynamic>.from(r);
            break;
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _receipt = found;
        _token = token;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loadingReceipt = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  /// Dialog teks. Mengembalikan null jika dibatalkan.
  Future<String?> _askText(
    String title, {
    required bool required,
    required String hint,
  }) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        String? errorText;
        return StatefulBuilder(
          builder: (context, setLocal) => AlertDialog(
            title: Text(title, style: const TextStyle(fontSize: 14)),
            content: TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(hintText: hint, errorText: errorText),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () {
                  final text = controller.text.trim();
                  if (required && text.isEmpty) {
                    setLocal(() => errorText = 'Wajib diisi');
                    return;
                  }
                  Navigator.pop(dialogContext, text);
                },
                child: const Text('Kirim'),
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
    return result;
  }

  Future<void> _run(Future<void> Function() action, String successMessage) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      _toast(successMessage);
      widget.onChanged();
    } on ApiException catch (e) {
      if (mounted) _toast(e.message);
    } catch (_) {
      if (mounted) _toast('Terjadi kesalahan. Periksa koneksi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _respond(bool accept) async {
    String? reason;
    if (!accept) {
      reason = await _askText(
        'Alasan penolakan (opsional)',
        required: false,
        hint: 'Mis. tanggal sudah penuh',
      );
      if (reason == null) return;
    }
    await _run(() async {
      await ApiClient.patch('/deals/${widget.dealId}/respond', body: {
        'status': accept ? 'accepted' : 'rejected',
        if (!accept && reason != null && reason.isNotEmpty) 'reason': reason,
      });
    }, accept ? 'Tanggal disetujui.' : 'Permintaan ditolak.');
  }

  Future<void> _validate(bool valid) async {
    final receiptId = _receipt?['id']?.toString();
    if (receiptId == null) return;
    String? note;
    if (!valid) {
      // Backend memakai catatan sebagai isi notifikasi, jadi wajib saat menolak.
      note = await _askText(
        'Alasan bukti ditolak',
        required: true,
        hint: 'Mis. nominal tidak sesuai / gambar buram',
      );
      if (note == null) return;
    }
    await _run(() async {
      await ApiClient.patch('/documents/vendor/receipts/$receiptId/validate',
          body: {
            'status': valid ? 'valid' : 'rejected',
            if (note != null && note.isNotEmpty) 'note': note,
          });
    }, valid ? 'Pembayaran divalidasi. Booking terkonfirmasi.' : 'Bukti ditolak.');
  }

  Widget _primary(String label, VoidCallback? onPressed) => ElevatedButton(
        onPressed: _busy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _rose,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      );

  Widget _outline(String label, VoidCallback? onPressed) => OutlinedButton(
        onPressed: _busy ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: _dark,
          side: const BorderSide(color: Color(0xFFE7B6B0)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      );

  Widget _info(String text, {Color color = _hint}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8F6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFF0DCD8)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: color),
        ),
      );

  static String _rupiah(num n) {
    final s = n.round().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return 'Rp$b';
  }

  /// Hasil pemeriksaan otomatis (OCR) saat pelanggan mengunggah bukti.
  /// Hanya bantuan: keputusan validasi tetap di tangan vendor.
  Widget _analysisPanel(dynamic raw) {
    if (raw is! Map || raw['status'] == null) return const SizedBox.shrink();
    final a = Map<String, dynamic>.from(raw);
    final status = a['status'].toString();

    if (status == 'tidak_tersedia') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _info('Pemeriksaan otomatis tidak tersedia. Periksa bukti secara manual.'),
      );
    }

    final ok = status == 'sesuai';
    final color = ok ? _green : const Color(0xFFC0392B);

    Widget row(String label, String value, {bool? match}) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(label, style: const TextStyle(fontSize: 10, color: _hint)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 10.5, color: _dark, fontWeight: FontWeight.w600),
            ),
          ),
          if (match != null)
            Icon(
              match ? Icons.check_circle : Icons.error_outline,
              size: 13,
              color: match ? _green : const Color(0xFFC0392B),
            ),
        ],
      ),
    );

    final amount = a['amountDetected'];
    final bank = a['bank'] is List ? (a['bank'] as List).join(', ') : '';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ok ? 'Pemeriksaan otomatis: sesuai' : 'Pemeriksaan otomatis: perlu dicek manual',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
          ),
          row(
            'Nominal terbaca',
            amount is num ? _rupiah(amount) : 'Tidak terbaca',
            match: a['amountMatches'] is bool ? a['amountMatches'] as bool : null,
          ),
          row(
            'Penerima',
            (a['recipientDetected'] ?? 'Tidak terbaca').toString(),
            match: a['recipientMatches'] is bool ? a['recipientMatches'] as bool : null,
          ),
          row('Status transfer', (a['transferStatus'] ?? '-').toString()),
          if ((a['date'] ?? '').toString().isNotEmpty) row('Tanggal', a['date'].toString()),
          if ((a['reference'] ?? '').toString().isNotEmpty) row('No. referensi', a['reference'].toString()),
          if (bank.isNotEmpty) row('Bank', bank),
          const SizedBox(height: 5),
          const Text(
            'OCR tidak dapat memastikan keaslian transaksi. Cocokkan dengan mutasi rekening Anda sebelum memvalidasi.',
            style: TextStyle(fontSize: 9, color: _hint, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _receiptSection() {
    if (_loadingReceipt) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (_error != null) {
      return Column(children: [
        _info(_error!),
        TextButton(onPressed: _loadReceipt, child: const Text('Coba lagi')),
      ]);
    }
    final receipt = _receipt;
    if (receipt == null) {
      return _info('Menunggu pelanggan mengunggah bukti pembayaran.');
    }

    final status = receipt['validationStatus']?.toString();
    final note = receipt['validationNote']?.toString();
    final url =
        '${ApiClient.baseUrl}/documents/vendor/receipts/${receipt['id']}/file';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bukti Pembayaran',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _dark,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 260),
            color: const Color(0xFFFBF1EE),
            // File bukti bersifat privat: wajib kirim token.
            child: Image.network(
              url,
              headers: {if (_token != null) 'Authorization': 'Bearer $_token'},
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const SizedBox(
                      height: 120,
                      child: Center(child: CircularProgressIndicator()),
                    ),
              errorBuilder: (_, __, ___) => const SizedBox(
                height: 120,
                child: Center(
                  child: Text(
                    'Gambar tidak dapat dimuat',
                    style: TextStyle(fontSize: 11, color: _hint),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _analysisPanel(receipt['ocrAnalysis']),
        if (status == 'pending' && widget.statusCode == 'accepted')
          Row(children: [
            Expanded(child: _outline('Tolak Bukti', () => _validate(false))),
            const SizedBox(width: 12),
            Expanded(child: _primary('Validasi', () => _validate(true))),
          ])
        else if (status == 'rejected')
          _info(
            'Bukti ditolak${note != null && note.isNotEmpty ? ': $note' : ''}. '
            'Menunggu pelanggan mengunggah ulang.',
          )
        else if (status == 'valid')
          _info('Pembayaran sudah divalidasi.', color: _green),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (widget.statusCode) {
      case 'pending':
        return Row(children: [
          Expanded(child: _outline('Tolak', () => _respond(false))),
          const SizedBox(width: 12),
          Expanded(child: _primary('Terima Tanggal', () => _respond(true))),
        ]);
      case 'accepted':
      case 'confirmed':
        return _receiptSection();
      default:
        return const SizedBox.shrink();
    }
  }
}