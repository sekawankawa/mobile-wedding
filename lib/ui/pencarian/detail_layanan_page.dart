import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:smart_wedding_planning_system/ui/form/form_booking_page.dart';

import '../../services/api_client.dart';
import '../../services/deal_service.dart';
import '../bottom_navigation.dart';
import '../home/detail_chat_page.dart';

class DetailLayananPage extends StatefulWidget {
  final String? packageId;
  final String? serviceItemId;
  final String? vendorId;
  final String? packageName;
  final String? vendorName;
  final String? location;
  final String? description;
  final int? price;
  final String? imageUrl;
  final String? category;
  final double ratingAvg;
  final bool isWo;
  final String? capacity;
  final List<String> facilities;
  final String? priceUnit;

  const DetailLayananPage({
    super.key,
    this.packageId,
    this.serviceItemId,
    this.vendorId,
    this.packageName,
    this.vendorName,
    this.location,
    this.description,
    this.price,
    this.imageUrl,
    this.category,
    this.ratingAvg = 0,
    this.isWo = false,
    this.capacity,
    this.facilities = const [],
    this.priceUnit,
  });

  @override
  State<DetailLayananPage> createState() => _DetailLayananPageState();
}

class _DetailLayananPageState extends State<DetailLayananPage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _pink = Color(0xFFE7B6B0);
  static const Color _dark = Color(0xFF493B38);
  static const Color _hint = Color(0xFF9A8985);
  static const Color _brown = Color(0xFF8A5A55);
  static const String _serif = 'PlayfairDisplay';

  String? get serviceName => widget.vendorName;
  String? get serviceCategory => widget.category;
  String? get location => widget.location;
  String? get capacity => widget.capacity;
  String? get packageName => widget.packageName;
  String? get packageDescription => widget.description;
  String? get serviceImage => widget.imageUrl;
  String get priceNote =>
      'Harga dan ketersediaan dapat dikonfirmasi oleh vendor.';

  String? get packagePrice {
    final p = widget.price;
    if (p == null) return null;
    final text = p.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return 'Rp$text';
  }

  String get _priceUnit {
    if (widget.packageId != null) return 'paket';
    final u = widget.priceUnit?.trim() ?? '';
    return u.isEmpty ? 'layanan' : u;
  }

  /// Fasilitas hanya ada untuk paket. Layanan satuan cukup memakai deskripsi.
  List<String> get facilities {
    if (widget.packageId == null) return const [];
    if (widget.facilities.isNotEmpty) return widget.facilities;
    final d = widget.description?.trim() ?? '';
    if (d.isEmpty) return const [];
    return d
        .split(RegExp(r'[·,;]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Widget _imageFallback() {
    return Container(
      color: const Color(0xFFF0D8D3),
      child: const Icon(Icons.image_outlined, color: _rose, size: 45),
    );
  }

  String _display(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '-';
    }
    return value;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _brown,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // =====================================================
  // CHAT VENDOR
  // =====================================================

  Future<void> _openChat() async {
    final vendorId = widget.vendorId;
    if (vendorId == null || vendorId.isEmpty) {
      _showMessage('Vendor tidak valid.');
      return;
    }
    try {
      final planId = await DealService.planId();
      final res = await ApiClient.post(
        '/chat/conversations',
        body: {'planId': planId, 'vendorId': vendorId},
      );
      final id = res is Map ? res['id']?.toString() : null;
      if (id == null || !mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailChatPage(conversationId: id)),
      );
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (_) {
      if (mounted) _showMessage('Gagal membuka chat.');
    }
  }

  // =====================================================
  // NAVIGASI BOOKING
  // =====================================================

  void _openBookingForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormBookingPage(
          packageName: packageName ?? 'Paket belum dipilih',
          packageLocation: location ?? '-',
          packageCapacity: capacity ?? '-',
          packageId: widget.packageId,
          serviceItemId: widget.serviceItemId,
          vendorId: widget.vendorId,
        ),
      ),
    );
  }

  // =====================================================
  // HEADER
  // =====================================================

  Widget _buildHeader() {
    return Row(
      children: [
        Image.asset(
          'assets/images/logo_header.png',
          width: 125,
          height: 42,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) {
            return const Text(
              'wedding+',
              style: TextStyle(fontFamily: _serif, fontSize: 23, color: _rose),
            );
          },
        ),
        const Spacer(),
        _headerButton(
          Icons.notifications_none,
          () => _showMessage('Belum ada notifikasi'),
          notification: true,
        ),
        const SizedBox(width: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(color: _brown.withOpacity(0.12), blurRadius: 10),
            ],
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: _pink,
                child: Icon(Icons.person, size: 15, color: Colors.white),
              ),
              SizedBox(width: 5),
              Icon(Icons.keyboard_arrow_down, size: 17, color: _dark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _headerButton(
    IconData icon,
    VoidCallback onTap, {
    bool notification = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: _brown.withOpacity(0.12), blurRadius: 10),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 19, color: _dark),
            if (notification)
              Positioned(
                top: 7,
                right: 8,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // JUDUL
  // =====================================================

  Widget _buildTitle() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: _rose, size: 22),
        ),
        const SizedBox(width: 13),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail Layanan',
              style: TextStyle(fontFamily: _serif, fontSize: 22, color: _dark),
            ),
            Text(
              'Pilihan istimewa untuk hari bahagiamu',
              style: TextStyle(fontSize: 9, color: _hint),
            ),
          ],
        ),
      ],
    );
  }

  // =====================================================
  // FOTO DAN INFORMASI LAYANAN
  // =====================================================

  Widget _buildServiceCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: 137,
                child: (serviceImage ?? '').startsWith('http')
                    ? Image.network(
                        serviceImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imageFallback(),
                      )
                    : Image.asset(
                        serviceImage ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imageFallback(),
                      ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    _display(serviceCategory),
                    style: const TextStyle(fontSize: 8, color: _rose),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _display(serviceName),
                        style: const TextStyle(
                          fontFamily: _serif,
                          fontSize: 17,
                          color: _dark,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.location_on_outlined,
                      color: _rose,
                      size: 12,
                    ),
                    Text(
                      _display(location),
                      style: const TextStyle(fontSize: 8, color: _hint),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFE9B65B), size: 12),
                    const SizedBox(width: 3),
                    Text(
                      widget.ratingAvg > 0
                          ? widget.ratingAvg.toStringAsFixed(1)
                          : 'Belum ada ulasan',
                      style: const TextStyle(fontSize: 8, color: _hint),
                    ),
                    if (widget.isWo) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: _pink,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'WO',
                          style: TextStyle(fontSize: 7, color: _brown),
                        ),
                      ),
                    ],
                    if ((capacity ?? '').isNotEmpty) ...[
                      const SizedBox(width: 5),
                      Text(
                        capacity!,
                        style: const TextStyle(fontSize: 8, color: _hint),
                      ),
                    ],
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 7),
                  child: Divider(height: 1, color: Color(0xFFF0DCD8)),
                ),
                Text(
                  _display(packageName),
                  style: const TextStyle(
                    fontFamily: _serif,
                    fontSize: 14,
                    color: _brown,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _display(packageDescription),
                  style: const TextStyle(fontSize: 8, color: _hint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // FASILITAS PAKET
  // =====================================================

  Widget _buildFacilities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sudah termasuk dalam paket',
          style: TextStyle(fontFamily: _serif, fontSize: 15, color: _brown),
        ),
        const SizedBox(height: 7),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(13),
          ),
          child: facilities.isEmpty
              ? const Text(
                  'Belum ada informasi fasilitas.',
                  style: TextStyle(fontSize: 9, color: _hint),
                )
              : Column(
                  children: List.generate(facilities.length, (index) {
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == facilities.length - 1 ? 0 : 9,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEDEA),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 11,
                              color: _rose,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              facilities[index],
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: _dark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
        ),
      ],
    );
  }

  // =====================================================
  // HARGA PAKET
  // =====================================================

  Widget _buildPrice() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Harga', style: TextStyle(fontSize: 8, color: _hint)),
        const SizedBox(height: 3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                _display(packagePrice),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: _rose,
                ),
              ),
            ),
            Text(
              '/ $_priceUnit',
              style: const TextStyle(fontSize: 8, color: _hint),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(priceNote, style: const TextStyle(fontSize: 7, color: _hint)),
      ],
    );
  }

  // =====================================================
  // TOMBOL CHAT DAN BOOKING
  // =====================================================

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              onPressed: _openChat,
              icon: const Icon(Icons.chat_outlined, size: 14),
              label: const Text('Chat Vendor', style: TextStyle(fontSize: 9)),
              style: OutlinedButton.styleFrom(
                foregroundColor: _rose,
                side: const BorderSide(color: _rose),
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: 38,
            child: ElevatedButton(
              onPressed: _openBookingForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: _rose,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Booking Sekarang', style: TextStyle(fontSize: 9)),
                  SizedBox(width: 5),
                  Icon(Icons.chevron_right, size: 16),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =====================================================
  // BOTTOM NAVIGATION
  // =====================================================

  Widget _glass({
    required Widget child,
    double radius = 24,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: const Color(0x99FFFFFF),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: const Color(0x99FFFFFF)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 23, color: _hint),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 9, color: _hint)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return _glass(
      radius: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(
            Icons.home_outlined,
            'Beranda',
            () => navigateToBottomTab(context, AppRoutes.home),
          ),
          _navItem(
            Icons.calendar_month_outlined,
            'Rencana',
            () => navigateToBottomTab(context, AppRoutes.rencana),
          ),
          _navItem(
            Icons.chat_bubble_outline,
            'Chat',
            () => navigateToBottomTab(context, AppRoutes.chat),
          ),
          _navItem(
            Icons.person_outline,
            'User',
            () => navigateToBottomTab(context, AppRoutes.user),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF1EE),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/home.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFCF4F0), Color(0xFFF3D6D0)],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: _buildHeader(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 3, 18, 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTitle(),
                        const SizedBox(height: 12),
                        _buildServiceCard(),
                        const SizedBox(height: 13),
                        if (facilities.isNotEmpty) ...[
                          _buildFacilities(),
                          const SizedBox(height: 13),
                        ],
                        _buildPrice(),
                        const SizedBox(height: 8),
                        _buildActionButtons(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _buildBottomNav(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
