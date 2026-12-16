import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/deals.dart';
import '../../models/json.dart';
import '../../services/api_client.dart';
import '../../services/deal_service.dart';

class BookingDetailPage extends StatefulWidget {
  final String dealId;
  const BookingDetailPage({super.key, required this.dealId});

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  static const _rose = Color(0xFFC58A85);
  static const _dark = Color(0xFF493B38);
  static const _hint = Color(0xFFA18F89);

  Deal? _deal;
  List<Receipt> _receipts = [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _say(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await DealService.get(widget.dealId);
      final r = await DealService.receipts(d);
      if (mounted) {
        setState(() {
          _deal = d;
          _receipts = r;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat booking.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _run(Future<void> Function() action, String ok) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) _say(ok);
      await _load();
    } on ApiException catch (e) {
      if (mounted) _say(e.message);
    } catch (_) {
      if (mounted) _say('Terjadi kesalahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reschedule() async {
    final d = _deal!;
    final now = DateTime.now();
    final current = DateTime.tryParse(d.eventDate) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(now) ? now : current,
      firstDate: now,
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    await _run(
      () => DealService.reschedule(d.id, isoDate(picked)),
      'Tanggal diajukan ulang',
    );
  }

  Future<void> _cancel() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Batalkan booking?'),
        content: const Text('Permintaan ini akan dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Ya, batalkan'),
          ),
        ],
      ),
    );
    if (yes == true)
      await _run(() => DealService.cancel(_deal!.id), 'Booking dibatalkan');
  }

  Future<void> _uploadProof() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _busy = true);
    try {
      final r = await DealService.uploadReceipt(_deal!, file);
      if (!mounted) return;
      setState(() => _busy = false);
      await _confirmDialog(r);
      await _load();
    } on ApiException catch (e) {
      if (mounted) _say(e.message);
    } catch (_) {
      if (mounted) _say('Gagal mengunggah bukti.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Hasil baca otomatis (OCR) boleh dikoreksi dulu sebelum dikonfirmasi.
  Future<void> _confirmDialog(Receipt r) async {
    final d = _deal!;
    final amountC = TextEditingController(
      text: (r.ocrAmount ?? r.amount ?? d.amount).round().toString(),
    );
    final recipientC = TextEditingController(
      text: r.ocrRecipient ?? d.vendorName,
    );
    var date = DateTime.tryParse(r.ocrDate ?? '') ?? DateTime.now();

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: const Text('Periksa data bukti bayar'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amountC,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
                ),
                TextField(
                  controller: recipientC,
                  decoration: const InputDecoration(labelText: 'Nama penerima'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal transfer'),
                  subtitle: Text(tanggalId(isoDate(date))),
                  onTap: () async {
                    final p = await showDatePicker(
                      context: c,
                      initialDate: date,
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                    );
                    if (p != null) setS(() => date = p);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Nanti'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _rose,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Konfirmasi'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;

    final amount = num.tryParse(
      amountC.text.replaceAll(RegExp(r'[^0-9.]'), ''),
    );
    if (amount == null || recipientC.text.trim().isEmpty) {
      _say('Jumlah dan nama penerima wajib diisi.');
      return;
    }
    try {
      await DealService.confirmReceipt(
        r.id,
        amount: amount,
        date: date,
        recipient: recipientC.text.trim(),
      );
      if (mounted) _say('Bukti bayar dikirim, menunggu validasi vendor');
    } on ApiException catch (e) {
      if (mounted) _say(e.message);
    }
  }

  Future<void> _reviewDialog() async {
    var rating = 5;
    final commentC = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: const Text('Beri ulasan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => IconButton(
                    onPressed: () => setS(() => rating = i + 1),
                    icon: Icon(
                      i < rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                  ),
                ),
              ),
              TextField(
                controller: commentC,
                maxLines: 3,
                maxLength: 1000,
                decoration: const InputDecoration(
                  hintText: 'Ceritakan pengalamanmu (opsional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _rose,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await _run(
        () => DealService.review(_deal!.id, rating, commentC.text),
        'Terima kasih atas ulasanmu',
      );
    }
  }

  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(l, style: const TextStyle(fontSize: 12, color: _hint)),
        ),
        Expanded(
          child: Text(v, style: const TextStyle(fontSize: 12, color: _dark)),
        ),
      ],
    ),
  );

  Widget _card(String title, List<Widget> children) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 15,
            color: _dark,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final d = _deal;
    return Scaffold(
      backgroundColor: const Color(0xFFFBF1EE),
      appBar: AppBar(
        title: Text(
          d?.code ?? 'Detail Booking',
          style: const TextStyle(fontFamily: 'PlayfairDisplay', color: _dark),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _dark),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || d == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _error ?? 'Data tidak ditemukan',
                    style: const TextStyle(color: _hint),
                  ),
                  TextButton(onPressed: _load, child: const Text('Coba lagi')),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _card('Status', [
                    Text(
                      d.statusLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _rose,
                      ),
                    ),
                    if (d.status == 'pending')
                      const Text(
                        'Vendor akan merespons permintaan tanggalmu.',
                        style: TextStyle(fontSize: 11, color: _hint),
                      ),
                    if (d.status == 'accepted' && d.confirmDeadline != null)
                      Text(
                        'Unggah bukti bayar sebelum ${tanggalId(d.confirmDeadline)}.',
                        style: const TextStyle(fontSize: 11, color: _hint),
                      ),
                    if (d.status == 'rejected' && d.rejectReason != null)
                      Text(
                        'Alasan: ${d.rejectReason}',
                        style: const TextStyle(fontSize: 11, color: Colors.red),
                      ),
                  ]),
                  _card('Ringkasan', [
                    _row('Vendor', d.vendorName),
                    _row('Kebutuhan', d.category),
                    _row('Tanggal acara', tanggalId(d.eventDate)),
                    _row('Total', rupiah(d.amount)),
                    _row('Jumlah tamu', '${d.guests}'),
                  ]),
                  _card('Data pernikahan', [
                    _row('Mempelai', '${d.groom} & ${d.bride}'),
                    _row('WhatsApp', d.whatsapp),
                    _row('Email', d.email ?? '-'),
                    _row('Lokasi', '${d.address}, ${d.city}'),
                    _row('Catatan', d.notes ?? '-'),
                  ]),
                  if (d.status == 'accepted' ||
                      d.status == 'confirmed' ||
                      _receipts.isNotEmpty)
                    _card('Bukti pembayaran', [
                      if (_receipts.isEmpty)
                        const Text(
                          'Belum ada bukti yang diunggah.',
                          style: TextStyle(fontSize: 12, color: _hint),
                        ),
                      for (final r in _receipts)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${r.amount != null ? rupiah(r.amount!) : 'Belum dikonfirmasi'} · ${r.label}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: _dark,
                                  ),
                                ),
                              ),
                              if (!r.confirmed)
                                TextButton(
                                  onPressed: () async {
                                    await _confirmDialog(r);
                                    _load();
                                  },
                                  child: const Text('Lengkapi'),
                                ),
                            ],
                          ),
                        ),
                      for (final r in _receipts.where((r) => r.note != null))
                        Text(
                          'Catatan vendor: ${r.note}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.red,
                          ),
                        ),
                      if (d.canPay)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _busy ? null : _uploadProof,
                              icon: const Icon(Icons.upload_file),
                              label: const Text('Unggah bukti bayar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _rose,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ]),
                  if (d.canChange || d.canReview)
                    Row(
                      children: [
                        if (d.canChange) ...[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _busy ? null : _reschedule,
                              child: const Text('Ubah tanggal'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              onPressed: _busy ? null : _cancel,
                              child: const Text('Batalkan'),
                            ),
                          ),
                        ],
                        if (d.canReview)
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _rose,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _busy ? null : _reviewDialog,
                              child: const Text('Beri ulasan'),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}
