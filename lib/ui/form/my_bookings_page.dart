// lib/ui/booking/my_bookings_page.dart (file baru)
import 'package:flutter/material.dart';

import '../../models/deals.dart';
import '../../models/json.dart';
import '../../services/api_client.dart';
import '../../services/deal_service.dart';
import 'booking_detail_page.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  static const _rose = Color(0xFFC58A85);
  static const _dark = Color(0xFF493B38);
  static const _hint = Color(0xFFA18F89);

  List<Deal> _deals = [];
  bool _loading = true;
  String? _error;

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
      final d = await DealService.list();
      if (mounted) setState(() => _deals = d);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat booking.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _color(String s) => switch (s) {
    'confirmed' => Colors.green,
    'accepted' => Colors.blue,
    'rejected' || 'cancelled' => Colors.red,
    _ => Colors.orange,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF1EE),
      appBar: AppBar(
        title: const Text(
          'Booking Saya',
          style: TextStyle(fontFamily: 'PlayfairDisplay', color: _dark),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _dark),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? ListView(
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Text(_error!, style: const TextStyle(color: _hint)),
                  ),
                  TextButton(onPressed: _load, child: const Text('Coba lagi')),
                ],
              )
            : _deals.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text(
                      'Belum ada booking.',
                      style: TextStyle(color: _hint),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _deals.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final d = _deals[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingDetailPage(dealId: d.id),
                        ),
                      );
                      _load();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  d.vendorName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: _dark,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: _color(d.status)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  d.statusLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: _color(d.status),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${d.code} · ${d.category}',
                            style: const TextStyle(fontSize: 11, color: _hint),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.event, size: 14, color: _rose),
                              const SizedBox(width: 4),
                              Text(
                                tanggalId(d.eventDate),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _dark,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                rupiah(d.amount),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _rose,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
