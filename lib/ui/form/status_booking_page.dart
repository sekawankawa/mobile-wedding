import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/booking_service.dart';
import 'booking_tracking_page.dart';

/// Daftar booking milik user (GET /bookings?planId=...).
/// Tap item -> buka BookingTrackingPage dengan bookingId.
class StatusBookingPage extends StatefulWidget {
  const StatusBookingPage({super.key});

  @override
  State<StatusBookingPage> createState() => _StatusBookingPageState();
}

class _StatusBookingPageState extends State<StatusBookingPage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF493B38);
  static const Color _brown = Color(0xFF8A5A55);
  static const Color _hint = Color(0xFFA18F89);
  static const String _serif = 'PlayfairDisplay';

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];
  String? _openingId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await BookingService.list();
      if (!mounted) return;
      setState(() {
        _items = rows
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat booking.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _label(String? state) {
    switch (state) {
      case 'menunggu_validasi_tanggal':
        return 'Menunggu validasi tanggal';
      case 'tanggal_disetujui':
        return 'Tanggal disetujui · Bayar';
      case 'tanggal_ditolak':
        return 'Tanggal ditolak';
      case 'menunggu_verifikasi_pembayaran':
        return 'Menunggu verifikasi pembayaran';
      case 'bukti_ditolak':
        return 'Bukti ditolak · Upload ulang';
      case 'terkonfirmasi':
        return 'Terkonfirmasi';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return state ?? '-';
    }
  }

  Color _color(String? state) {
    switch (state) {
      case 'terkonfirmasi':
        return const Color(0xFF638B70);
      case 'tanggal_ditolak':
      case 'bukti_ditolak':
      case 'dibatalkan':
        return const Color(0xFFC0645C);
      default:
        return const Color(0xFFB28A45);
    }
  }

  BookingStatus _toStatus(String? state) {
    switch (state) {
      case 'tanggal_disetujui':
        return BookingStatus.approved;
      case 'tanggal_ditolak':
      case 'dibatalkan':
        return BookingStatus.rejected;
      case 'menunggu_verifikasi_pembayaran':
        return BookingStatus.verifyingPayment;
      case 'bukti_ditolak':
        return BookingStatus.needsCorrection;
      case 'terkonfirmasi':
        return BookingStatus.confirmed;
      default:
        return BookingStatus.waitingDate;
    }
  }

  String _date(dynamic raw) {
    final s = raw?.toString() ?? '';
    return s.length >= 10 ? s.substring(0, 10) : (s.isEmpty ? '-' : s);
  }

  Future<void> _open(Map<String, dynamic> item) async {
    final id = item['id']?.toString();
    if (id == null || _openingId != null) return;
    setState(() => _openingId = id);
    try {
      final d = await BookingService.detail(id);
      if (!mounted) return;
      final form = d['form'] is Map
          ? Map<String, dynamic>.from(d['form'] as Map)
          : <String, dynamic>{};
      final pkg = d['package'] is Map
          ? Map<String, dynamic>.from(d['package'] as Map)
          : <String, dynamic>{};
      final vendor = d['vendor'] is Map
          ? Map<String, dynamic>.from(d['vendor'] as Map)
          : <String, dynamic>{};

      String s(dynamic v) => (v ?? '').toString();
      final alamat = [
        s(form['addressLine']),
        s(form['district']),
        s(form['city']),
        s(form['province']),
      ].where((e) => e.isNotEmpty).join(', ');

      final payment = d['payment'] is Map
          ? Map<String, dynamic>.from(d['payment'] as Map)
          : <String, dynamic>{};
      final receipt = d['receipt'] is Map
          ? Map<String, dynamic>.from(d['receipt'] as Map)
          : <String, dynamic>{};
      final state = d['state']?.toString();
      final reason = state == 'bukti_ditolak'
          ? s(receipt['validationNote'])
          : s(d['rejectReason']);

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingTrackingPage(
            bookingId: id,
            totalPrice: BookingService.rupiah(d['totalCost']),
            bankName: s(payment['bankName']).isEmpty ? null : s(payment['bankName']),
            accountNumber: s(payment['accountNumber']).isEmpty
                ? null
                : s(payment['accountNumber']),
            accountHolder: s(payment['accountHolder']).isEmpty
                ? null
                : s(payment['accountHolder']),
            rejectReason: reason.isEmpty ? null : reason,
            isCancelled: state == 'dibatalkan',
            packageName: s(pkg['name']).isEmpty
                ? s(item['packageName'])
                : s(pkg['name']),
            vendorName: s(vendor['storeName']).isEmpty
                ? s(item['vendorName'])
                : s(vendor['storeName']),
            bookingCode: s(d['bookingCode']).isEmpty
                ? s(item['bookingCode'])
                : s(d['bookingCode']),
            conversationId: s(d['conversationId']).isEmpty
                ? null
                : s(d['conversationId']),
            packageLocation: s(vendor['city']).isEmpty ? '-' : s(vendor['city']),
            packageCapacity: s(pkg['maxGuests']).isEmpty
                ? '-'
                : 'Maks. ${s(pkg['maxGuests'])} tamu',
            selectedDate: _date(d['eventDate']),
            namaPria: s(form['groomName']),
            namaWanita: s(form['brideName']),
            whatsapp: s(form['whatsapp']),
            email: s(form['contactEmail']).isEmpty ? '-' : s(form['contactEmail']),
            jumlahTamu: s(form['guestCount']),
            alamat: alamat,
            detailAlamat: s(form['addressDetail']),
            catatan: s(form['notes']),
            packageId: pkg['id']?.toString(),
            vendorId: vendor['id']?.toString(),
            initialStatus: _toStatus(d['state']?.toString()),
          ),
        ),
      );
      if (mounted) _load();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: _brown),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka detail booking.')),
        );
      }
    } finally {
      if (mounted) setState(() => _openingId = null);
    }
  }

  Widget _card(Map<String, dynamic> item) {
    final state = item['state']?.toString();
    final color = _color(state);
    final opening = _openingId == item['id']?.toString();
    return GestureDetector(
      onTap: () => _open(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (item['bookingCode'] ?? 'Booking').toString(),
                    style: const TextStyle(fontSize: 10, color: _hint),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    (item['vendorName'] ?? '-').toString(),
                    style: const TextStyle(
                      fontFamily: _serif,
                      fontSize: 15,
                      color: _dark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item['packageName'] ?? 'Tanpa paket'} · ${_date(item['eventDate'])}',
                    style: const TextStyle(fontSize: 11, color: _brown),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    BookingService.rupiah(item['amount']),
                    style: const TextStyle(
                      fontSize: 12,
                      color: _rose,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _label(state),
                      style: TextStyle(
                        fontSize: 10,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            opening
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right, color: _hint),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: _brown)),
            TextButton(onPressed: _load, child: const Text('Coba lagi')),
          ],
        ),
      );
    }
    if (_items.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          Center(
            child: Text(
              'Belum ada booking.\nPilih paket di Pencarian lalu ajukan booking.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _hint, fontSize: 12),
            ),
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: _items.map(_card).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF1EE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _dark,
        title: const Text(
          'Status Booking',
          style: TextStyle(fontFamily: _serif, fontSize: 18, color: _dark),
        ),
      ),
      body: RefreshIndicator(onRefresh: _load, child: _body()),
    );
  }
}