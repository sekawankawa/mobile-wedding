import 'dart:ui';

import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../bottom_navigation.dart';
import 'detail_layanan_page.dart';
import 'package_recommendation_service.dart';

class PencarianPage extends StatefulWidget {
  const PencarianPage({super.key});

  @override
  State<PencarianPage> createState() => _PencarianPageState();
}

class _PencarianPageState extends State<PencarianPage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _pink = Color(0xFFE7B6B0);
  static const Color _textDark = Color(0xFF3D3533);
  static const Color _brown = Color(0xFF8A5A55);
  static const Color _hint = Color(0xFF9A8F8D);
  static const Color _fieldFill = Color(0xFFFDF8F7);
  static const String _serif = 'PlayfairDisplay';

  final PackageRecommendationService _service =
      const PackageRecommendationService();

  final bool _hasNotification = true;
  bool _loading = true;
  String? _error;
  BrowseResult? _data;
  String _mode = 'package'; // 'package' | 'item'
  bool _navigatingHome = false;

  int get _budget => _data?.budget ?? 0;
  List<WeddingPackage> get _packages => _data?.allPackages ?? const [];
  List<MatchedItem> get _items => _data?.allItems ?? const [];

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
      final data = await _service.load();
      if (!mounted) return;
      setState(() => _data = data);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat paket & layanan.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _handleBack() {
    if (_navigatingHome) return;
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      _navigatingHome = true;
      navigateToBottomTab(context, AppRoutes.home);
    }
  }

  String _formatRupiah(int value) {
    final text = value.toString();
    final result = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      result.write(text[i]);
      final remaining = text.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp$result';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: _brown,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // Navigasi ke halaman Detail Layanan.
  void _openDetailLayanan(WeddingPackage package) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailLayananPage(
          packageId: package.id,
          vendorId: package.vendorId,
          packageName: package.name,
          vendorName: package.vendorName,
          location: package.location,
          description: package.description,
          price: package.price,
          imageUrl: package.imageUrl.isEmpty ? null : package.imageUrl,
          category: package.venue == '-' ? 'Paket pernikahan' : package.venue,
          ratingAvg: package.ratingAvg,
          isWo: package.isWo,
          capacity: package.capacityLabel,
          facilities: package.facilities,
        ),
      ),
    );
  }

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

  // Header halaman.
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset(
          'assets/images/logo_header.png',
          height: 45,
          errorBuilder: (context, error, stackTrace) {
            return const Text(
              '♡ wedding+',
              style: TextStyle(fontFamily: _serif, fontSize: 19, color: _rose),
            );
          },
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () {
                _showMessage('Belum ada notifikasi');
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Color(0x22000000), blurRadius: 8),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none,
                      color: _textDark,
                      size: 21,
                    ),
                    if (_hasNotification)
                      Positioned(
                        top: 8,
                        right: 9,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'logout') {
                  _showMessage('Silakan keluar melalui halaman Home');
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'logout', child: Text('Keluar')),
              ],
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(color: Color(0x22000000), blurRadius: 8),
                  ],
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: _pink,
                      child: Icon(Icons.person, size: 17, color: Colors.white),
                    ),
                    SizedBox(width: 3),
                    Icon(Icons.keyboard_arrow_down, color: _textDark, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTag(String text, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1EE),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: _rose),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: _rose,
            ),
          ),
        ],
      ),
    );
  }

  // Kartu rekomendasi paket.
  Widget _buildPackageCard(WeddingPackage package) {
    return GestureDetector(
      onTap: () => _openDetailLayanan(package),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF3E4E0)),
          boxShadow: [
            BoxShadow(
              color: _brown.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (package.isAiPick) ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8E3E0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome, size: 11, color: _rose),
                        const SizedBox(width: 3),
                        Text(
                          package.aiLabel.isEmpty
                              ? 'Recommendation by AI'
                              : package.aiLabel,
                          style: const TextStyle(fontSize: 9, color: _rose),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${package.matchScore}% cocok',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _rose,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            if (package.imageUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  package.imageUrl,
                  width: double.infinity,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.shrink();
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildTag(package.theme, icon: Icons.auto_awesome_outlined),
                _buildTag(package.venue, icon: Icons.location_city_outlined),
                _buildTag(package.capacityLabel, icon: Icons.people_outline),
                if (_budget > 0 && package.price > _budget) _overBudgetTag(),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              package.name,
              style: const TextStyle(
                fontFamily: _serif,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.storefront_outlined, size: 14, color: _brown),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${package.vendorName} · ${package.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _brown,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              package.description,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                color: _textDark,
              ),
            ),
            if (package.facilities.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _fieldFill,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fasilitas Paket:',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: _brown,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      package.facilities.map((item) => '• $item').join('\n'),
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: _hint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1, color: Color(0xFFF3E4E0)),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Harga Paket',
                        style: TextStyle(fontSize: 10, color: _hint),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatRupiah(package.price),
                        style: const TextStyle(
                          fontSize: 15,
                          color: _rose,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _openDetailLayanan(package),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _rose,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Lihat Detail',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text, {IconData? icon}) => Row(
    children: [
      if (icon != null) ...[
        Icon(icon, size: 16, color: _rose),
        const SizedBox(width: 6),
      ],
      Text(
        text,
        style: const TextStyle(fontFamily: _serif, fontSize: 15, color: _brown),
      ),
    ],
  );

  Widget _subTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 4),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: _hint,
      ),
    ),
  );

  Widget _buildDreamPrompt() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.auto_awesome, color: _rose, size: 28),
          const SizedBox(height: 8),
          const Text(
            'Isi impian pernikahanmu dulu',
            style: TextStyle(
              fontFamily: _serif,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Isi anggaran, tema, jumlah tamu, dan venue di halaman Rencana agar AI bisa merekomendasikan paket yang cocok.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, height: 1.4, color: _hint),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => navigateToBottomTab(context, AppRoutes.rencana),
            style: ElevatedButton.styleFrom(
              backgroundColor: _rose,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Ke Halaman Rencana',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggle() {
    Widget chip(String value, String label) {
      final selected = _mode == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _mode = value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? _rose : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF3E4E0)),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : _textDark,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          chip('package', 'Paket (${_packages.length})'),
          const SizedBox(width: 8),
          chip('item', 'Layanan Satuan (${_items.length})'),
        ],
      ),
    );
  }

  Widget _overBudgetTag() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF1D6),
      borderRadius: BorderRadius.circular(10),
    ),
    child: const Text(
      'Di atas anggaran',
      style: TextStyle(fontSize: 9, color: Color(0xFFB7791F)),
    ),
  );

  Widget _buildItemCard(MatchedItem item) {
    final over = _budget > 0 && item.price > _budget;
    return GestureDetector(
      onTap: () => _openDetailItem(item),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF3E4E0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.isAiPick) ...[
              Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 11, color: _rose),
                  const SizedBox(width: 3),
                  Text(
                    item.aiLabel,
                    style: const TextStyle(fontSize: 9, color: _rose),
                  ),
                  const Spacer(),
                  Text(
                    '${item.matchScore}% cocok',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _rose,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildTag(item.category, icon: Icons.category_outlined),
                _buildTag(item.location, icon: Icons.place_outlined),
                if (over) _overBudgetTag(),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.name,
              style: const TextStyle(
                fontFamily: _serif,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.vendorName,
              style: const TextStyle(fontSize: 11.5, color: _hint),
            ),
            if (item.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, color: _hint),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              '${_formatRupiah(item.price)}'
              '${item.unit.isNotEmpty ? ' / ${item.unit}' : ''}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _rose,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetailItem(MatchedItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailLayananPage(
          serviceItemId: item.id,
          vendorId: item.vendorId,
          packageName: item.name,
          vendorName: item.vendorName,
          location: item.location,
          description: item.description,
          price: item.price,
          category: item.category,
          ratingAvg: item.ratingAvg,
          isWo: item.isWo,
          priceUnit: item.unit,
        ),
      ),
    );
  }

  List<Widget> _buildBody() {
    if (_loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator(color: _rose)),
        ),
      ];
    }
    if (_error != null) {
      return [
        _buildEmptyOrInitialState(
          icon: Icons.wifi_off_outlined,
          title: 'Gagal memuat',
          subtitle: _error!,
        ),
        Center(
          child: TextButton(onPressed: _load, child: const Text('Coba lagi')),
        ),
      ];
    }

    final d = _data!;
    final allEmpty = _mode == 'item' ? _items.isEmpty : _packages.isEmpty;

    return [
      _sectionTitle('Rekomendasi by AI', icon: Icons.auto_awesome),
      const SizedBox(height: 10),
      if (!d.hasDream)
        _buildDreamPrompt()
      else if (d.aiPackages.isEmpty && d.aiItems.isEmpty)
        _buildEmptyOrInitialState(
          icon: Icons.search_off_outlined,
          title: 'Belum ada yang cocok',
          subtitle:
              'Belum ada paket atau layanan yang pas dengan impianmu. Coba ubah anggaran atau tema di halaman Rencana.',
        )
      else ...[
        if (d.aiPackages.isNotEmpty) ...[
          _subTitle('Paket untukmu'),
          ...d.aiPackages.map(_buildPackageCard),
        ],
        if (d.aiItems.isNotEmpty) ...[
          _subTitle('Layanan satuan untukmu'),
          ...d.aiItems.map(_buildItemCard),
        ],
      ],
      const SizedBox(height: 20),
      _sectionTitle('Semua Paket & Layanan'),
      const SizedBox(height: 10),
      _buildModeToggle(),
      if (allEmpty)
        _buildEmptyOrInitialState(
          icon: Icons.inventory_2_outlined,
          title: _mode == 'item'
              ? 'Belum ada layanan satuan'
              : 'Belum ada paket',
          subtitle: 'Vendor belum menambahkan data di kategori ini.',
        )
      else if (_mode == 'item')
        ..._items.map(_buildItemCard)
      else
        ..._packages.map(_buildPackageCard),
    ];
  }

  Widget _buildEmptyOrInitialState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: _pink),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: _serif,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, height: 1.4, color: _hint),
          ),
        ],
      ),
    );
  }

  // Navigasi bawah.
  Widget _navItem(
    IconData icon,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 26, color: selected ? _textDark : _hint),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: selected ? _textDark : _hint,
                decoration: selected ? TextDecoration.underline : null,
              ),
            ),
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
          _navItem(Icons.home_outlined, 'Beranda', false, () {
            navigateToBottomTab(context, AppRoutes.home);
          }),
          _navItem(Icons.search, 'Cari Layanan', true, () {
            navigateToBottomTab(context, AppRoutes.pencarian, isCurrent: true);
          }),
          _navItem(Icons.monetization_on_outlined, 'Tabungan', false, () {
            navigateToBottomTab(context, AppRoutes.tabungan);
          }),
          _navItem(Icons.person_outline, 'User', false, () {
            navigateToBottomTab(context, AppRoutes.user);
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFBF1EE),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/home.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: const BoxDecoration(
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
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: _handleBack,
                                child: const Icon(
                                  Icons.arrow_back,
                                  size: 22,
                                  color: _brown,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Pencarian',
                                      style: TextStyle(
                                        fontFamily: _serif,
                                        fontSize: 21,
                                        color: _textDark,
                                      ),
                                    ),
                                    Text(
                                      'Rekomendasi AI dan semua paket & layanan',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: _hint,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          ..._buildBody(),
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
            const FloatingChatBubble(),
          ],
        ),
      ),
    );
  }
}