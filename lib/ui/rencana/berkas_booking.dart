import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:smart_wedding_planning_system/ui/atur_tanggal_page.dart';
import 'package:smart_wedding_planning_system/ui/rencana_page.dart';

import '../bottom_navigation.dart';
import '../../services/api_client.dart';
import '../../services/session.dart' as app_session;
import '../../services/wedding_feature_service.dart';

class BerkasBookingPage extends StatefulWidget {
  const BerkasBookingPage({
    super.key,
    this.onBerandaTap,
    this.onRencanaTap,
    this.onChatTap,
    this.onUserTap,
  });

  final VoidCallback? onBerandaTap;
  final VoidCallback? onRencanaTap;
  final VoidCallback? onChatTap;
  final VoidCallback? onUserTap;

  @override
  State<BerkasBookingPage> createState() => _BerkasBookingPageState();
}

class _BerkasBookingPageState extends State<BerkasBookingPage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF493B38);
  static const Color _hint = Color(0xFFA18F89);
  static const Color _line = Color(0xFFF0DFDA);
  static const Color _pink = Color(0xFFF9EAE6);

  bool? ktpUploaded;
  bool? familyCardUploaded;
  bool? marriageLetterUploaded;
  final Map<String, String> _documentTaskIds = {};
  bool _isLoadingDocuments = false;

  int get _completedTasks => [
    ktpUploaded,
    familyCardUploaded,
    marriageLetterUploaded,
  ].where((value) => value == true).length;

  int get _progress => ((_completedTasks / 3) * 100).round();

  @override
  void initState() {
    super.initState();

    _loadWeddingDocuments();
  }

  Future<void> _loadWeddingDocuments() async {
    if (!mounted) return;
    setState(() => _isLoadingDocuments = true);
    try {
      await WeddingFeatureService.getCurrentPlan();
      final planId = await app_session.Session.getPlanId();
      if (planId == null) {
        throw ApiException('Buat rencana pernikahan terlebih dahulu.', 400);
      }

      var response = await ApiClient.get('/documents/tasks?planId=$planId');
      var tasks = response is List ? response : <dynamic>[];
      const defaultTitles = [
        'KTP kedua calon pengantin',
        'Kartu Keluarga kedua calon',
        'Surat pengantar nikah',
      ];
      if (tasks.isEmpty) {
        for (final title in defaultTitles) {
          await ApiClient.post(
            '/documents/tasks',
            body: {'planId': planId, 'title': title},
          );
        }
        response = await ApiClient.get('/documents/tasks?planId=$planId');
        tasks = response is List ? response : <dynamic>[];
      }

      final ids = <String, String>{};
      var ktp = false;
      var kk = false;
      var surat = false;
      for (final item in tasks) {
        if (item is! Map<String, dynamic>) continue;
        final title = (item['title'] ?? '').toString().toLowerCase();
        final id = item['id']?.toString();
        final uploaded = item['isDone'] == true;
        if (title.contains('ktp')) {
          if (id != null) ids['ktp'] = id;
          ktp = uploaded;
        } else if (title.contains('kartu keluarga')) {
          if (id != null) ids['kk'] = id;
          kk = uploaded;
        } else if (title.contains('surat pengantar')) {
          if (id != null) ids['surat'] = id;
          surat = uploaded;
        }
      }

      if (!mounted) return;
      setState(() {
        _documentTaskIds
          ..clear()
          ..addAll(ids);
        ktpUploaded = ktp;
        familyCardUploaded = kk;
        marriageLetterUploaded = surat;
      });
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (_) {
      if (mounted) _showMessage('Gagal memuat dokumen pernikahan.');
    } finally {
      if (mounted) setState(() => _isLoadingDocuments = false);
    }
  }

  bool _isDone(String key) {
    if (key == 'ktp') return ktpUploaded == true;
    if (key == 'kk') return familyCardUploaded == true;
    return marriageLetterUploaded == true;
  }

  void _setDone(String key, bool value) {
    if (!mounted) return;
    setState(() {
      if (key == 'ktp') {
        ktpUploaded = value;
      } else if (key == 'kk') {
        familyCardUploaded = value;
      } else {
        marriageLetterUploaded = value;
      }
    });
  }

  Future<void> _toggleDocument(String key) async {
    final taskId = _documentTaskIds[key];
    if (taskId == null) {
      _showMessage('Daftar berkas belum termuat. Coba muat ulang halaman.');
      return;
    }
    final before = _isDone(key);
    _setDone(key, !before); // langsung terlihat, dibatalkan bila gagal
    try {
      await ApiClient.patch(
        '/documents/tasks/$taskId',
        body: {'isDone': !before},
      );
    } on ApiException catch (e) {
      _setDone(key, before);
      if (mounted) _showMessage(e.message);
    } catch (_) {
      _setDone(key, before);
      if (mounted) _showMessage('Gagal menyimpan centang.');
    }
  }

  // ==================================================
  // BUILD UTAMA
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4DAD4),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/home.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFF9F6), Color(0xFFF1D0C9)],
                    ),
                  ),
                );
              },
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(17, 15, 17, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 24),
                        _buildTitle(),
                        const SizedBox(height: 13),
                        _buildTopNavbar(),
                        const SizedBox(height: 14),
                        _buildProgressCard(),
                        const SizedBox(height: 17),
                        _buildDocumentSection(),
                        const SizedBox(height: 14),
                        _buildTipsCard(),
                      ],
                    ),
                  ),
                ),
                _buildBottomNav(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // HEADER - SAMA DENGAN HOME PAGE
  // ==================================================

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

  Widget _buildLogo() {
    return Image.asset(
      'assets/images/logo_header.png',
      width: 145,
      height: 55,
      fit: BoxFit.contain,
      alignment: Alignment.centerLeft,
      errorBuilder: (context, error, stackTrace) {
        return const Text(
          'wedding+',
          style: TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 22,
            color: _rose,
          ),
        );
      },
    );
  }

  Widget _buildBell() {
    return GestureDetector(
      onTap: () => _showMessage('Notifikasi belum tersedia'),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _rose.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.notifications_none, size: 22, color: _dark),
            Positioned(
              top: 9,
              right: 9,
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

  Widget _buildProfileMenu() {
    return GestureDetector(
      onTap: () => _showMessage('Menu profil belum dihubungkan'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: _rose.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFFE7B6B0),
              child: Icon(Icons.person, size: 17, color: Colors.white),
            ),
            SizedBox(width: 5),
            Icon(Icons.keyboard_arrow_down, size: 19, color: _dark),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // JUDUL
  // ==================================================

  Widget _buildTitle() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Berkas & kepastian hari\nbahagia',
          style: TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 23,
            height: 1.12,
            color: _dark,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Lengkapi berkasmu, selangkah lebih dekat ke hari itu.',
          style: TextStyle(fontSize: 10, color: _hint),
        ),
      ],
    );
  }

  // ==================================================
  // TOP NAVBAR (RENCANA | ATUR TANGGAL | DOKUMEN)
  // ==================================================

  Widget _glass({
    required Widget child,
    double radius = 20,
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
            color: const Color(0x66FFFFFF),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: const Color(0x99FFFFFF)),
          ),
          child: child,
        ),
      ),
    );
  }

  void _navigateToTopTab(Widget page) {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  Widget _topNavItem(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? _rose : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Colors.white : _hint,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopNavbar() {
    return _glass(
      radius: 14,
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _topNavItem('Rencana', false, () {
            _navigateToTopTab(const RencanaPage());
          }),
          _topNavItem('Atur Tanggal', false, () {
            _navigateToTopTab(const AturTanggalPage());
          }),
          _topNavItem('Dokumen', true, () {}),
        ],
      ),
    );
  }

  // ==================================================
  // PROGRESS
  // ==================================================

  Widget _buildProgressCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$_completedTasks dari 3 berkas sudah disiapkan',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _dark,
                  ),
                ),
              ),
              Text(
                '$_progress%',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: _rose,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _completedTasks / 3,
              minHeight: 4,
              backgroundColor: _line,
              valueColor: const AlwaysStoppedAnimation<Color>(_rose),
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Centang sendiri setiap berkas yang sudah kamu siapkan.',
            style: TextStyle(fontSize: 9, height: 1.4, color: _hint),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // DAFTAR BERKAS PERNIKAHAN
  // ==================================================

  Widget _buildDocumentSection() {
    const docs = [
      {
        'key': 'ktp',
        'title': 'KTP kedua calon pengantin',
        'hint': 'Siapkan KTP asli dan fotokopi. Pastikan masih berlaku dan datanya sama dengan Kartu Keluarga.',
      },
      {
        'key': 'kk',
        'title': 'Kartu Keluarga kedua calon',
        'hint': 'Siapkan KK asli dan fotokopi. Jika ada perubahan data, perbarui dulu di kelurahan atau Dukcapil.',
      },
      {
        'key': 'surat',
        'title': 'Surat pengantar nikah',
        'hint': 'Umumnya diurus di kelurahan atau desa tempat tinggal. Syarat bisa berbeda tiap daerah, jadi konfirmasi ke KUA setempat.',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Berkas pernikahan',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontSize: 17,
                  color: _dark,
                ),
              ),
            ),
            Text(
              '$_completedTasks/3 siap',
              style: const TextStyle(fontSize: 9, color: _hint),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.96),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              for (var i = 0; i < docs.length; i++)
                _buildDocumentItem(
                  title: docs[i]['title']!,
                  hint: docs[i]['hint']!,
                  done: _isDone(docs[i]['key']!),
                  onTap: () => _toggleDocument(docs[i]['key']!),
                  isLast: i == docs.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentItem({
    required String title,
    required String hint,
    required bool done,
    required VoidCallback onTap,
    required bool isLast,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: _line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 16,
              height: 16,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: done ? _rose : Colors.white,
                border: Border.all(
                  color: done ? _rose : const Color(0xFFD9BEB7),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: done
                  ? const Icon(Icons.check, color: Colors.white, size: 13)
                  : null,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: _dark,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hint,
                    style: const TextStyle(
                      fontSize: 8,
                      height: 1.4,
                      color: _hint,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _pink,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Tips: daftarkan pernikahan ke KUA jauh-jauh hari sebelum tanggal acara. '
        'Umumnya ada batas minimal hari kerja sebelum akad, dan syarat dapat berbeda '
        'di tiap daerah. Tanyakan langsung ke KUA setempat.',
        style: TextStyle(fontSize: 8, height: 1.5, color: _dark),
      ),
    );
  }

  // ==================================================
  // BOTTOM NAVIGATION - KONSISTEN DENGAN HOME & ASISTEN
  // ==================================================

  Widget _buildBottomNav() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.70),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(
            Icons.home_outlined,
            'Beranda',
            widget.onBerandaTap ??
                () => navigateToBottomTab(context, AppRoutes.home),
          ),
          _navItem(
            Icons.calendar_month_outlined,
            'Rencana',
            widget.onRencanaTap ??
                () => navigateToBottomTab(context, AppRoutes.rencana),
            selected: true,
          ),
          _navItem(
            Icons.chat_bubble_outline,
            'Chat',
            widget.onChatTap ??
                () => navigateToBottomTab(context, AppRoutes.chat),
          ),
          _navItem(
            Icons.person_outline,
            'User',
            widget.onUserTap ??
                () => navigateToBottomTab(context, AppRoutes.user),
          ),
        ],
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool selected = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 23,
              color: selected ? _dark : const Color(0xFF8E8582),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: selected ? _dark : _hint,
                decoration: selected
                    ? TextDecoration.underline
                    : TextDecoration.none,
                decorationThickness: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================================================
  // PESAN SEMENTARA
  // ==================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}
