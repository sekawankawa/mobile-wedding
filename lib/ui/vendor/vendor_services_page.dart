
import 'dart:ui';
import 'package:flutter/material.dart';
import 'vendor_service_detail_page.dart';

class VendorServicesPage extends StatefulWidget {
  const VendorServicesPage({super.key});

  @override
  State<VendorServicesPage> createState() => _VendorServicesPageState();
}

class _VendorServicesPageState extends State<VendorServicesPage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _pink = Color(0xFFE7B6B0);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);
  static const String _serif = 'PlayfairDisplay';

  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'Semua';
  bool _hasNotification = true;

  final List<Map<String, dynamic>> _services = [
    {
      'name': 'Nama Layanan',
      'description': 'Deskripsi singkat layanan.',
      'price': 'Rp1.900.000',
      'type': 'Dekorasi',
      'updatedAt': '01 Desember 2026',
      'information': [
        'Dekorasi untuk 500 tamu',
        'Termasuk bunga dan backdrop',
        'Termasuk pemasangan dan pembongkaran',
      ],
      'imageUrl': '',
      'status': 'Aktif',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildLogo() {
    return Transform.translate(
      offset: const Offset(-15, -10),
      child: Image.asset(
        'assets/images/logo_header.png',
        height: 60,
        errorBuilder: (context, error, stackTrace) {
          return const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite, color: _rose, size: 26),
              SizedBox(width: 6),
              Text(
                'wedding+',
                style: TextStyle(
                  color: _rose,
                  fontSize: 20,
                  fontFamily: _serif,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 12, top: 5),
      child: Row(
        children: [
          _buildLogo(),
          const Spacer(),
          GestureDetector(
            onTap: () {
              setState(() => _hasNotification = false);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Belum ada notifikasi')),
              );
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Color(0x22000000), blurRadius: 6),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none,
                    color: _dark,
                    size: 23,
                  ),
                  if (_hasNotification)
                    Positioned(
                      top: 8,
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
          ),
          const SizedBox(width: 9),
          PopupMenuButton<String>(
            offset: const Offset(0, 45),
            onSelected: (value) {
              if (value == 'logout') {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Menu keluar')),
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'profil',
                child: Text('Profil Bisnis'),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Text('Keluar'),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [
                  BoxShadow(color: Color(0x22000000), blurRadius: 6),
                ],
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: _pink,
                    child: Icon(
                      Icons.person,
                      size: 17,
                      color: Colors.white,
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: _dark,
                    size: 19,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageTitle() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: _dark,
            size: 24,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(width: 16),
        const Text(
          'Kelola Layanan',
          style: TextStyle(
            fontFamily: _serif,
            fontSize: 23,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _services.length.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: _rose,
              fontSize: 27,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Text(
            'Total Layanan',
            style: TextStyle(
              color: _hint,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      height: 39,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFF0DCD8)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(fontSize: 11),
        decoration: const InputDecoration(
          hintText: 'Cari layanan...',
          hintStyle: TextStyle(color: _hint, fontSize: 10),
          prefixIcon: Icon(
            Icons.search,
            color: _brownColor,
            size: 18,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final filters = ['Semua', 'Aktif', 'Nonaktif'];

    return Row(
      children: filters.map((filter) {
        final selected = _selectedFilter == filter;

        return GestureDetector(
          onTap: () => setState(() => _selectedFilter = filter),
          child: Container(
            margin: const EdgeInsets.only(right: 7),
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFFEFEC) : Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              filter,
              style: TextStyle(
                fontSize: 10,
                color: selected ? _rose : _dark,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  List<Map<String, dynamic>> get _filteredServices {
    return _services.where((service) {
      final matchesFilter = _selectedFilter == 'Semua' ||
          service['status'] == _selectedFilter;

      final matchesSearch = service['name']
          .toString()
          .toLowerCase()
          .contains(_searchController.text.toLowerCase());

      return matchesFilter && matchesSearch;
    }).toList();
  }


Widget _buildServiceCard(Map<String, dynamic> service) {
  final isActive = service['status'] == 'Aktif';

  return InkWell(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VendorServiceDetailPage(
            service: service,
          ),
        ),
      );
    },
    borderRadius: BorderRadius.circular(12),
    child: Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 82,
            height: 66,
            decoration: BoxDecoration(
              color: const Color(0xFFD9D9D9),
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Center(
              child: Text(
                'foto',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service['name'].toString(),
                  style: const TextStyle(
                    color: _rose,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                Text(
                  service['description'].toString(),
                  style: const TextStyle(
                    color: _hint,
                    fontSize: 9,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  service['price'].toString(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? _rose : _hint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    service['status'].toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 16,
            height: 16,
            decoration: const BoxDecoration(
              color: _pink,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_right,
              size: 15,
              color: _dark,
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildAddButton() {
    return SizedBox(
      width: double.infinity,
      height: 39,
      child: ElevatedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Halaman tambah layanan belum dibuat'),
            ),
          );
        },
        icon: const Icon(Icons.add_circle_outline, size: 18),
        label: const Text(
          'Tambah Layanan',
          style: TextStyle(fontSize: 12),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
      ),
    );
  }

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
              errorBuilder: (context, error, stackTrace) {
                return const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFFCF4F0),
                        Color(0xFFF3D6D0),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPageTitle(),
                        const SizedBox(height: 7),
                        const Padding(
                          padding: EdgeInsets.only(left: 16),
                          child: Text(
                            'Atur layanan dan penawaran bisnis Anda',
                            style: TextStyle(
                              color: _hint,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildSummaryCard(),
                        const SizedBox(height: 14),
                        const Text(
                          'Daftar Layanan',
                          style: TextStyle(
                            fontFamily: _serif,
                            fontSize: 13,
                            color: _dark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildSearch(),
                        const SizedBox(height: 8),
                        _buildFilters(),
                        const SizedBox(height: 12),
                        if (_filteredServices.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(25),
                              child: Text(
                                'Layanan tidak ditemukan',
                                style: TextStyle(
                                  color: _hint,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          )
                        else
                          ..._filteredServices.map(_buildServiceCard),
                        const SizedBox(height: 1),
                        _buildAddButton(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const Color _brownColor = Color(0xFF8A5A55);
