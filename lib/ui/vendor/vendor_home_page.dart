import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../login_page.dart';
import 'vendor_api_service.dart';

import 'vendor_bottom_navigation.dart';

import 'vendor_services_page.dart';
import 'vendor_booking_page.dart';
import 'profile_page.dart';
import 'vendor_schedule_page.dart';
import '../home/chat_page.dart';

class VendorHomePage extends StatefulWidget {
  const VendorHomePage({super.key});

  @override
  State<VendorHomePage> createState() => _VendorHomePageState();
}

class _VendorHomePageState extends State<VendorHomePage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _pink = Color(0xFFE7B6B0);
  static const Color _cream = Color(0xFFFFF8F6);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);

  static const String _serif = 'PlayfairDisplay';

  int _selectedIndex = 0;
  bool hasNotification = false;
  bool _isLoading = true;
  String? _loadError;
  Map<String, dynamic> _dashboard = {};
  Map<String, dynamic> get _vendor => VendorApiService.asMap(_dashboard['vendor']);
  Map<String, dynamic> get _stats => VendorApiService.asMap(_dashboard['stats']);
  List<dynamic> get _activities => VendorApiService.asList(_dashboard['activities']);
  List<dynamic> get _requests => VendorApiService.asList(_dashboard['bookingRequests']);
  List<dynamic> get _reviews => VendorApiService.asList(_dashboard['reviews'] is Map ? _dashboard['reviews']['latest'] : null);

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      final data = await VendorApiService.dashboard();
      if (!mounted) return;
      setState(() { _dashboard = data; _isLoading = false; _loadError = null; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _isLoading = false; _loadError = e.toString(); });
    }
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: _dark,
        ),
      ),
    );
  }

  // LOGO SAMA DENGAN HOME USER
  Widget _buildLogo() {
    return Transform.translate(
      offset: const Offset(-30.0, -23.0),
      child: Image.asset(
        'assets/images/logo_header.png',
        height: 60,
        errorBuilder: (context, error, stackTrace) {
          return const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite, color: _rose, size: 26),
              SizedBox(width: 6),
              Text('wedding+', style: TextStyle(color: _rose, fontSize: 20)),
            ],
          );
        },
      ),
    );
  }

  // TOMBOL NOTIFIKASI SAMA DENGAN HOME USER
  Widget _buildBell() {
    return GestureDetector(
      onTap: () {
        setState(() {
          hasNotification = false;
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Belum ada notifikasi')));
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 8)],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.notifications_none, color: _dark, size: 22),
            if (hasNotification)
              Positioned(
                top: 9,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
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

  // MENU PROFIL SAMA DENGAN HOME USER
  Widget _buildProfileMenu() {
    return PopupMenuButton<String>(
      offset: const Offset(0, 46),
      onSelected: (value) {
        if (value == 'logout') {
          AuthService.logout().then((_) {
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          });
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem<String>(value: 'logout', child: Text('Keluar')),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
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
            SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, color: _dark),
          ],
        ),
      ),
    );
  }

  // HEADER UTAMA SAMA DENGAN HOME USER
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildLogo(),

        Transform.translate(
          offset: const Offset(0, -8),
          child: Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Row(
              children: [
                _buildBell(),
                const SizedBox(width: 10),
                _buildProfileMenu(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _activityCard({
    required String title,
    required String subtitle,
    required String count,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(icon, color: _rose, size: 23),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _dark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 10, color: _hint),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _pink,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count Baru',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({required String number, required String title}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              number,
              style: const TextStyle(
                color: _rose,
                fontSize: 29,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(title, style: const TextStyle(color: _hint, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _businessMenu({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 105,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: _dark, size: 23),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  color: _rose,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _hint, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scheduleCard(String title, String date) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _dark,
            ),
          ),
          const SizedBox(height: 5),
          Text(date, style: const TextStyle(fontSize: 10, color: _hint)),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_isLoading) const LinearProgressIndicator(minHeight: 2, color: _rose),
        if (_loadError != null)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
            Expanded(child: Text(_loadError!, style: const TextStyle(color: Colors.red, fontSize: 10))),
            TextButton(onPressed: _loadDashboard, child: const Text('Muat ulang')),
          ])),
        const SizedBox(height: 5),

        _buildHeader(),

        const SizedBox(height: 22),

        Text(
          'Halo, ${_vendor['storeName'] ?? 'Vendor'}!',
          style: TextStyle(
            fontSize: 25,
            fontFamily: _serif,
            color: Colors.black,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Rekap seluruh aktivitas layanan anda',
          style: TextStyle(fontSize: 11, color: _hint),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            const Text('Status: ', style: TextStyle(fontSize: 11)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE7F5E8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                (_vendor['isVerified'] == true ? 'Terverifikasi' : (_vendor['verificationStatus'] ?? 'Menunggu Verifikasi').toString()),
                style: const TextStyle(color: Colors.green, fontSize: 10),
              ),
            ),
          ],
        ),

        const SizedBox(height: 17),

        _sectionTitle('Ringkasan Aktivitas'),

        Row(
          children: [
            _summaryCard(number: ((_stats['active'] ?? 0).toString().padLeft(2, '0')), title: 'Aktif Booking'),
            const SizedBox(width: 12),
            _summaryCard(number: ((_stats['pending'] ?? 0).toString().padLeft(2, '0')), title: 'Perlu Respons'),
          ],
        ),

        const SizedBox(height: 17),

        _sectionTitle('Aktivitas yang Perlu Ditangani'),

        if (_activities.isEmpty)
          const Text('Belum ada aktivitas terbaru.', style: TextStyle(fontSize: 10, color: _hint))
        else
          ..._activities.take(3).map((item) {
            final activity = VendorApiService.asMap(item);
            final isProof = activity['type'] == 'payment_proof';
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _activityCard(
                title: (activity['title'] ?? (isProof ? 'Bukti Transaksi' : 'Pesan Baru')).toString(),
                subtitle: (activity['body'] ?? '').toString(),
                count: (activity['unreadCount'] ?? (isProof ? 1 : 0)).toString(),
                icon: isProof ? Icons.receipt_long_outlined : Icons.chat_bubble_outline,
              ),
            );
          }),

        const SizedBox(height: 17),

        _sectionTitle('Kelola Bisnis'),

        Row(
          children: [
            _businessMenu(
              icon: Icons.inventory_2_outlined,
              title: 'Kelola Layanan',
              subtitle: 'Atur semua ketentuan layanan anda',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VendorServicesPage(),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            _businessMenu(
              icon: Icons.storefront_outlined,
              title: 'Profil Bisnis',
              subtitle: 'Atur informasi usaha.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return const VendorBusinessProfilePage();
                    },
                  ),
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 17),

        _sectionTitle('Jadwal Terdekat'),

        if (_requests.isEmpty)
          const Text('Belum ada booking yang perlu ditampilkan.', style: TextStyle(fontSize: 10, color: _hint))
        else
          ..._requests.take(3).map((item) {
            final booking = VendorApiService.asMap(item);
            return _scheduleCard(
              (booking['couple'] ?? 'Pelanggan').toString(),
              '${booking['packageName'] ?? 'Paket'} · ${booking['eventDate'] ?? '-'}',
            );
          }),

        const SizedBox(height: 15),
      ],
    );
  }

  // ignore: unused_element
  Widget _buildBottomNavigation() {
    return VendorBottomNavigation(
      selectedIndex: 0,
      onTap: (index) {
        if (index == 0) {
          // Sudah berada di halaman Beranda
        } else if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const VendorBookingPage()),
          );
        } else if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const VendorSchedulePage()),
          );
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ChatPage()),
          );
        }
      },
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
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                  child: _buildHomeContent(),
                )),
              ),

              VendorBottomNavigation(
                selectedIndex: _selectedIndex,
                onTap: (index) {
                  if (index == 1) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const VendorBookingPage()));
                  } else if (index == 2) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const VendorSchedulePage()));
                  } else if (index == 3) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPage()));
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
