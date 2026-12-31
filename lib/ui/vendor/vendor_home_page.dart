import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../home/chat_page.dart';
import '../login_page.dart';
import '../notifikasi/notification_bell.dart';
import 'profile_page.dart';
import 'vendor_api_service.dart';
import 'vendor_booking_page.dart';
import 'vendor_bottom_navigation.dart';
import 'vendor_navigation.dart';
import 'vendor_services_page.dart';

class VendorHomePage extends StatefulWidget {
  const VendorHomePage({super.key});

  @override
  State<VendorHomePage> createState() => _VendorHomePageState();
}

class _VendorHomePageState extends State<VendorHomePage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _brown = Color(0xFF8A4F4A);
  static const Color _pink = Color(0xFFE7B6B0);
  static const Color _blush = Color(0xFFF3DDD6);
  static const Color _sage = Color(0xFFE6EDE3);
  static const Color _cream = Color(0xFFFFF8F6);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);
  static const Color _green = Color(0xFF638B70);
  static const String _serif = 'PlayfairDisplay';

  final int _selectedIndex = 0;
  bool _isLoading = true;
  bool _busy = false;
  String? _loadError;
  Map<String, dynamic> _dashboard = {};

  Map<String, dynamic> get _vendor =>
      VendorApiService.asMap(_dashboard['vendor']);
  Map<String, dynamic> get _stats =>
      VendorApiService.asMap(_dashboard['stats']);
  List<dynamic> get _requests =>
      VendorApiService.asList(_dashboard['bookingRequests']);

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      final data = await VendorApiService.dashboard();
      if (!mounted) return;
      setState(() {
        _dashboard = data;
        _isLoading = false;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = e.toString();
      });
    }
  }

  // ---------------------------------------------------------------- helper

  int _int(dynamic v) => int.tryParse((v ?? 0).toString()) ?? 0;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi,';
    if (h < 15) return 'Selamat siang,';
    if (h < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }

  String _date(dynamic v) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final d = DateTime.tryParse((v ?? '').toString());
    if (d == null) return (v ?? '-').toString();
    return '${d.day} ${bulan[d.month - 1]} ${d.year}';
  }

  void _open(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    ).then((_) => _loadDashboard());
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _respond(Map<String, dynamic> b, bool accept) async {
    if (_busy) return;
    String? reason;
    if (!accept) {
      final ctrl = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Tolak booking?'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              hintText: 'Alasan (opsional), mis. tanggal sudah penuh',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Tolak'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      reason = ctrl.text.trim();
    }

    setState(() => _busy = true);
    try {
      await ApiClient.patch(
        '/deals/${b['id']}/respond',
        body: {
          'status': accept ? 'accepted' : 'rejected',
          if (!accept && reason != null && reason.isNotEmpty) 'reason': reason,
        },
      );
      if (!mounted) return;
      _toast(accept ? 'Booking diterima.' : 'Booking ditolak.');
      await _loadDashboard();
    } on ApiException catch (e) {
      if (mounted) _toast(e.message);
    } catch (_) {
      if (mounted) _toast('Terjadi kesalahan. Periksa koneksi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------------------------------------------------------------- header

  Widget _buildProfileMenu() {
    return PopupMenuButton<String>(
      offset: const Offset(0, 46),
      onSelected: (value) {
        if (value == 'profil') {
          _open(const VendorBusinessProfilePage());
        } else if (value == 'logout') {
          AuthService.logout().then((_) {
            if (!mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          });
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem<String>(value: 'profil', child: Text('Profil Usaha')),
        PopupMenuItem<String>(value: 'logout', child: Text('Keluar')),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 8)],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: _pink,
              child: Icon(Icons.person, size: 18, color: Colors.white),
            ),
            Icon(Icons.keyboard_arrow_down, color: _dark, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Text(
          'wedding+',
          style: TextStyle(fontSize: 24, fontFamily: _serif, color: _rose),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: _blush,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'VENDOR',
            style: TextStyle(
              fontSize: 9,
              letterSpacing: 0.6,
              color: _brown,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Spacer(),
        const NotificationBell(size: 40, iconSize: 22),
        const SizedBox(width: 10),
        _buildProfileMenu(),
      ],
    );
  }

  Widget _buildStoreRow() {
    final logo = (_vendor['logoUrl'] ?? '').toString();
    final verified = _vendor['isVerified'] == true;
    final status = verified
        ? 'Usaha terverifikasi'
        : (_vendor['verificationStatus'] ?? 'Menunggu verifikasi').toString();

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 56,
            height: 56,
            color: _blush,
            child: logo.isNotEmpty
                ? Image.network(
                    logo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.storefront_outlined,
                      color: _rose,
                      size: 28,
                    ),
                  )
                : const Icon(Icons.storefront_outlined, color: _rose, size: 28),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: const TextStyle(fontSize: 11, color: _hint),
              ),
              Text(
                (_vendor['storeName'] ?? 'Mitra').toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 24,
                  fontFamily: _serif,
                  color: _dark,
                ),
              ),
              Row(
                children: [
                  Icon(
                    verified
                        ? Icons.verified_user_outlined
                        : Icons.hourglass_top,
                    size: 13,
                    color: verified ? _green : _hint,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: verified ? _green : _hint,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- ringkasan

  Widget _summaryBox(String number, String label, {Color? color}) {
    return Expanded(
      child: Container(
        height: 72,
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        decoration: BoxDecoration(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              number,
              style: const TextStyle(
                fontSize: 26,
                fontFamily: _serif,
                color: _brown,
              ),
            ),
            Text(label, style: const TextStyle(fontSize: 10.5, color: _dark)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return Row(
      children: [
        _summaryBox(_int(_stats['total']).toString(), 'Total'),
        const SizedBox(width: 8),
        _summaryBox(
          _int(_stats['pending']).toString(),
          'Menunggu',
          color: _blush,
        ),
        const SizedBox(width: 8),
        _summaryBox(_int(_stats['active']).toString(), 'Aktif', color: _sage),
        const SizedBox(width: 8),
        _summaryBox(_int(_stats['completed']).toString(), 'Selesai'),
      ],
    );
  }

  Widget _sectionHeader(
    String title, {
    String? action,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontFamily: _serif,
                color: _dark,
              ),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  action,
                  style: const TextStyle(fontSize: 11.5, color: _dark),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- booking

  Widget _statusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: _blush,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Menunggu',
        style: TextStyle(
          fontSize: 11,
          color: _brown,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _featuredRequest(Map<String, dynamic> b) {
    final unread = _int(b['unreadMessages']);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _blush),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1AC58A85),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (b['couple'] ?? 'Pelanggan').toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _dark,
                  ),
                ),
              ),
              _statusChip(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            (b['packageName'] ?? 'Paket').toString(),
            style: const TextStyle(fontSize: 12, color: _hint),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: _brown,
              ),
              const SizedBox(width: 6),
              Text(
                '${_date(b['eventDate'])} · ${b['guestCount'] ?? '-'} tamu',
                style: const TextStyle(fontSize: 12, color: _dark),
              ),
            ],
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => _open(const ChatPage()),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _blush.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.chat_bubble_outline,
                    size: 15,
                    color: _brown,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Diskusi via chat',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: _brown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (unread > 0)
                    Text(
                      '$unread baru',
                      style: const TextStyle(
                        fontSize: 11,
                        color: _brown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: _busy ? null : () => _respond(b, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _brown,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Terima',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    onPressed: _busy ? null : () => _respond(b, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _dark,
                      side: const BorderSide(color: Color(0xFFD9C9C5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Tolak',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Booking hanya dikonfirmasi setelah Anda terima.',
            style: TextStyle(fontSize: 10, color: _hint),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _open(const VendorBookingPage()),
            child: const Row(
              children: [
                Expanded(
                  child: Text(
                    'Lihat Detail',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _dark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, size: 20, color: _dark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactRequest(Map<String, dynamic> b) {
    return InkWell(
      onTap: () => _open(const VendorBookingPage()),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 6)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    (b['couple'] ?? 'Pelanggan').toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: _dark,
                    ),
                  ),
                ),
                const Text(
                  'Menunggu',
                  style: TextStyle(
                    fontSize: 11,
                    color: _brown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              (b['packageName'] ?? 'Paket').toString(),
              style: const TextStyle(fontSize: 11, color: _hint),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _date(b['eventDate']),
                    style: const TextStyle(fontSize: 11.5, color: _dark),
                  ),
                ),
                const Text(
                  'Lihat Detail',
                  style: TextStyle(
                    fontSize: 11,
                    color: _brown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 11.5, color: _hint),
      ),
    );
  }

  // ---------------------------------------------------------------- kelola usaha

  Widget _manageTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(color: Color(0x10000000), blurRadius: 6),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: _brown, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _dark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- isi

  Widget _buildContent() {
    final pending = _int(_stats['pending']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_isLoading)
          const LinearProgressIndicator(minHeight: 2, color: _rose),
        if (_loadError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _loadError!,
                    style: const TextStyle(color: Colors.red, fontSize: 10),
                  ),
                ),
                TextButton(
                  onPressed: _loadDashboard,
                  child: const Text('Muat ulang'),
                ),
              ],
            ),
          ),
        _buildHeader(),
        const SizedBox(height: 16),
        _buildStoreRow(),
        const SizedBox(height: 22),
        _sectionHeader('Ringkasan bisnis', action: 'Semua waktu'),
        _buildSummary(),
        const SizedBox(height: 26),
        _sectionHeader(
          'Permintaan booking',
          action: pending > 0 ? 'Lihat $pending' : null,
          onAction: () => _open(const VendorBookingPage()),
        ),
        if (_requests.isEmpty)
          _emptyBox('Belum ada permintaan booking yang menunggu respons.')
        else ...[
          _featuredRequest(VendorApiService.asMap(_requests.first)),
          ..._requests
              .skip(1)
              .take(2)
              .map((e) => _compactRequest(VendorApiService.asMap(e))),
        ],
        const SizedBox(height: 16),
        _sectionHeader('Kelola usaha Anda'),
        Row(
          children: [
            _manageTile(
              icon: Icons.storefront_outlined,
              title: 'Profil Usaha',
              onTap: () => _open(const VendorBusinessProfilePage()),
            ),
            const SizedBox(width: 10),
            _manageTile(
              icon: Icons.inventory_2_outlined,
              title: 'Manajemen Paket/Layanan',
              onTap: () => _open(const VendorServicesPage()),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF8F6), Color(0xFFFFF4F0), Color(0xFFF3D9D5)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadDashboard,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                    child: _buildContent(),
                  ),
                ),
              ),
              VendorBottomNavigation(
                selectedIndex: _selectedIndex,
                onTap: (index) =>
                    navigateVendorTab(context, from: 0, to: index),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
