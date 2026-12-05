
import 'package:flutter/material.dart';

class VendorBusinessProfilePage extends StatelessWidget {
  const VendorBusinessProfilePage({super.key});

  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);
  static const Color _cream = Color(0xFFFBF1EE);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildProfileHeader(context),
                    _buildProfileContent(),
                  ],
                ),
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // Header dengan tombol kembali dan edit
  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      height: 110,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFF8F6),
            Color(0xFFFFF4F0),
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back,
                  color: _dark,
                  size: 20,
                ),
              ),

              const SizedBox(width: 4),

              const Text(
                'Profil',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontSize: 22,
                  color: _dark,
                ),
              ),

              const Spacer(),

              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Fitur edit profil akan dibuat berikutnya.',
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.edit_outlined,
                  color: _dark,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Konten profil bisnis
  Widget _buildProfileContent() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      child: Column(
        children: [
          _buildBusinessIdentity(),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBusinessInformation(),

                const SizedBox(height: 18),

                _buildAboutBusiness(),

                const SizedBox(height: 18),

                _buildOperationalHours(),

                const SizedBox(height: 12),

                _buildServiceArea(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Foto, nama bisnis, kategori, dan status
  Widget _buildBusinessIdentity() {
    return Transform.translate(
      offset: const Offset(0, -50),
      child: Column(
        children: [
          Container(
            width: 108,
            height: 108,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 5,
              ),
            ),
            child: const Icon(
              Icons.storefront,
              size: 42,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'Deka Garage',
            style: TextStyle(
              fontFamily: 'PlayfairDisplay',
              fontSize: 18,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 4),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: _rose,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Bisnis Aktif',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
              ),
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Bengkel Pesawat - Vendor Wedding+',
            style: TextStyle(
              fontSize: 9,
              color: _hint,
            ),
          ),
        ],
      ),
    );
  }

  // Informasi dasar bisnis
  Widget _buildBusinessInformation() {
    return Column(
      children: [
        _infoItem(
          icon: Icons.storefront_outlined,
          title: 'Nama Bisnis',
          value: 'Deka Garage',
        ),

        _infoItem(
          icon: Icons.local_offer_outlined,
          title: 'Kategori',
          value: 'Bengkel Pesawat',
        ),

        _infoItem(
          icon: Icons.location_on_outlined,
          title: 'Lokasi',
          value: 'jl. masjid darussalam ds. kesadikan kec. tarub',
        ),

        _infoItem(
          icon: Icons.phone_outlined,
          title: 'Telepon',
          value: '08 sisanya kapan',
        ),

        _infoItem(
          icon: Icons.mail_outline,
          title: 'Email',
          value: 'dekagarage@gmail.com',
        ),

        _infoItem(
          icon: Icons.camera_alt_outlined,
          title: 'Instagram',
          value: '@dekagarage19',
        ),
      ],
    );
  }

  // Tentang bisnis
  Widget _buildAboutBusiness() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tentang Bisnis',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _dark,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Menyediakan Bore up, tune up, service segala macam '
          'kendaraan kecuali kapal selam',
          style: TextStyle(
            fontSize: 9,
            height: 1.4,
            color: _dark,
          ),
        ),
      ],
    );
  }

  // Jam operasional
  Widget _buildOperationalHours() {
    return _navigationInfoItem(
      icon: Icons.access_time,
      title: 'Jam Operasional',
      value: '07:00 - 18:00',
      onTap: () {},
    );
  }

  // Area layanan
  Widget _buildServiceArea() {
    return _navigationInfoItem(
      icon: Icons.map_outlined,
      title: 'Area layanan',
      value: 'Tegal dan sekitarnya',
      onTap: () {},
    );
  }

  // Item informasi dengan icon
  Widget _infoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color: _dark,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 9,
                    color: _dark,
                  ),
                ),

                const SizedBox(height: 1),

                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 9,
                    color: _rose,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Item jam operasional dan area layanan
  Widget _navigationInfoItem({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: _dark,
            ),

            const SizedBox(width: 8),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 9,
                      color: _dark,
                    ),
                  ),

                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 9,
                      color: _rose,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
              size: 17,
              color: _dark,
            ),
          ],
        ),
      ),
    );
  }

  // Logo Wedding+ di bagian bawah
  Widget _buildFooter() {
  return Container(
    width: double.infinity,
    color: Colors.white,
    padding: const EdgeInsets.only(
      top: 20,
      bottom: 18,
    ),
    child: Center(
      child: Image.asset(
        'assets/images/logo_header.png',
        width: 145,
        height: 45,
        fit: BoxFit.contain,
      ),
    ),
  );
}
}
