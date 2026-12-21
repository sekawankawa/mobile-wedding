import 'package:flutter/material.dart';
import 'vendor_api_service.dart';

class VendorBusinessProfilePage extends StatefulWidget {
  const VendorBusinessProfilePage({super.key});

  @override
  State<VendorBusinessProfilePage> createState() => _VendorBusinessProfilePageState();
}

class _VendorBusinessProfilePageState extends State<VendorBusinessProfilePage> {
  Map<String, dynamic> _profile = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() { super.initState(); _loadProfile(); }

  Future<void> _loadProfile() async {
    try {
      final data = await VendorApiService.profile();
      if (!mounted) return;
      setState(() { _profile = data; _isLoading = false; _errorMessage = null; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _isLoading = false; _errorMessage = e.toString(); });
    }
  }

  Future<void> _editProfile() async {
    final store = TextEditingController(text: (_profile['storeName'] ?? '').toString());
    final description = TextEditingController(text: (_profile['description'] ?? '').toString());
    final phone = TextEditingController(text: (_profile['phone'] ?? '').toString());
    final address = TextEditingController(text: (_profile['address'] ?? '').toString());
    final city = TextEditingController(text: (_profile['city'] ?? '').toString());
    final bankName = TextEditingController(text: (_profile['bankName'] ?? '').toString());
    final bankNumber = TextEditingController(text: (_profile['bankAccountNumber'] ?? '').toString());
    final bankHolder = TextEditingController(text: (_profile['bankAccountHolder'] ?? '').toString());
    const optional = {'Deskripsi', 'Nama bank', 'Nomor rekening', 'Atas nama rekening'};
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Edit Profil Bisnis'),
      content: SingleChildScrollView(child: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final entry in <String, TextEditingController>{'Nama bisnis': store, 'Deskripsi': description, 'Telepon': phone, 'Alamat': address, 'Kota': city, 'Nama bank': bankName, 'Nomor rekening': bankNumber, 'Atas nama rekening': bankHolder}.entries)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: TextFormField(controller: entry.value, maxLines: entry.key == 'Deskripsi' || entry.key == 'Alamat' ? 2 : 1, keyboardType: entry.key == 'Nomor rekening' ? TextInputType.number : TextInputType.text, decoration: InputDecoration(labelText: entry.key, helperText: entry.key == 'Nomor rekening' ? 'Rekening tujuan pembayaran dari pelanggan (6-30 digit)' : null), validator: (v) {
          final text = (v ?? '').trim();
          if (text.isEmpty) return optional.contains(entry.key) ? null : 'Wajib diisi';
          if (entry.key == 'Nomor rekening' && !RegExp(r'^\d{6,30}$').hasMatch(text)) return 'Hanya angka, 6-30 digit';
          return null;
        })),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')), ElevatedButton(onPressed: () async {
        if (!formKey.currentState!.validate()) return;
        try {
          await VendorApiService.updateProfile({
            'storeName': store.text.trim(),
            'description': description.text.trim(),
            'phone': phone.text.trim(),
            'address': address.text.trim(),
            'city': city.text.trim(),
            if (bankName.text.trim().isNotEmpty) 'bankName': bankName.text.trim(),
            if (bankNumber.text.trim().isNotEmpty) 'bankAccountNumber': bankNumber.text.trim(),
            if (bankHolder.text.trim().isNotEmpty) 'bankAccountHolder': bankHolder.text.trim(),
          });
          if (ctx.mounted) Navigator.pop(ctx, true);
        } catch (e) { if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Gagal menyimpan profil: $e'))); }
      }, child: const Text('Simpan'))],
    ));
    store.dispose(); description.dispose(); phone.dispose(); address.dispose(); city.dispose(); bankName.dispose(); bankNumber.dispose(); bankHolder.dispose();
    if (saved == true) _loadProfile();
  }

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
                    if (_isLoading) const Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: _rose)),
                    if (_errorMessage != null) Padding(padding: const EdgeInsets.all(16), child: Column(children: [Text(_errorMessage!, style: const TextStyle(color: Colors.red)), TextButton(onPressed: _loadProfile, child: const Text('Coba lagi'))])),
                    if (!_isLoading && _errorMessage == null) _buildProfileContent(),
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
                onPressed: _editProfile,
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

          Text(
            (_profile['storeName'] ?? 'Nama Bisnis').toString(),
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
            child: Text(
              (_profile['verificationStatus'] ?? 'Menunggu Verifikasi').toString(),
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
              ),
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Vendor Wedding+',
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
          value: (_profile['storeName'] ?? '-').toString(),
        ),

        _infoItem(
          icon: Icons.local_offer_outlined,
          title: 'Kategori',
          value: 'Belum tersedia',
        ),

        _infoItem(
          icon: Icons.location_on_outlined,
          title: 'Lokasi',
          value: (_profile['address'] ?? '-').toString(),
        ),

        _infoItem(
          icon: Icons.phone_outlined,
          title: 'Telepon',
          value: (_profile['phone'] ?? '-').toString(),
        ),

        _infoItem(
          icon: Icons.mail_outline,
          title: 'Email',
          value: 'Tidak tersedia dari endpoint profil vendor',
        ),

        _infoItem(
          icon: Icons.camera_alt_outlined,
          title: 'Instagram',
          value: 'Tidak tersedia',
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

        Text(
          (_profile['description'] ?? 'Belum ada deskripsi bisnis.').toString(),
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
      value: 'Belum tersedia',
      onTap: () {},
    );
  }

  // Area layanan
  Widget _buildServiceArea() {
    return _navigationInfoItem(
      icon: Icons.map_outlined,
      title: 'Area layanan',
      value: (_profile['city'] ?? '-').toString(),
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