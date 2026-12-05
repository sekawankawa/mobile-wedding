import 'package:flutter/material.dart';

class VendorServiceDetailPage extends StatefulWidget {
  final Map<String, dynamic> service;

  const VendorServiceDetailPage({
    super.key,
    required this.service,
  });

  @override
  State<VendorServiceDetailPage> createState() =>
      _VendorServiceDetailPageState();
}

class _VendorServiceDetailPageState
    extends State<VendorServiceDetailPage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);
  static const Color _line = Color(0xFFF0DCD8);

  static const String _serif = 'PlayfairDisplay';

  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _isActive = widget.service['status'] == 'Aktif';
  }

  // Mengubah status layanan.
  void _toggleStatus() {
    setState(() {
      _isActive = !_isActive;
      widget.service['status'] = _isActive ? 'Aktif' : 'Nonaktif';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isActive
              ? 'Layanan berhasil diaktifkan'
              : 'Layanan berhasil dinonaktifkan',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Tombol kembali dan judul halaman.
  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: const Icon(
            Icons.reply_outlined,
            color: _dark,
            size: 29,
          ),
        ),
        const SizedBox(width: 15),
        const Text(
          'Detail Layanan',
          style: TextStyle(
            fontFamily: _serif,
            fontSize: 25,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  // Foto layanan.
  Widget _buildServiceImage() {
    final imageUrl = widget.service['imageUrl']?.toString() ?? '';

    return Container(
      width: double.infinity,
      height: 165,
      decoration: BoxDecoration(
        color: const Color(0xFFD9D9D9),
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl.isNotEmpty
          ? Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Center(
                child: Text(
                  'foto',
                  style: TextStyle(fontSize: 25),
                ),
              ),
            )
          : const Center(
              child: Text(
                'foto',
                style: TextStyle(fontSize: 25),
              ),
            ),
    );
  }

  // Informasi nama, harga, jenis, dan tanggal update.
  Widget _buildServiceIdentity() {
    final name = widget.service['name']?.toString() ?? 'Nama Layanan';
    final price = widget.service['price']?.toString() ?? 'Rp0';
    final type = widget.service['type']?.toString() ?? 'Jenis';
    final updatedAt =
        widget.service['updatedAt']?.toString() ?? 'updateAt';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          price,
          style: const TextStyle(
            color: _rose,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$type - $updatedAt',
          style: const TextStyle(
            color: _hint,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // Deskripsi layanan.
  Widget _buildDescription() {
    final description =
        widget.service['description']?.toString() ??
        'Belum ada deskripsi layanan.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Deskripsi',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          description,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  // Informasi tambahan dalam bentuk list.
  Widget _buildInformation() {
    final rawInformation = widget.service['information'];

    final List<String> information = rawInformation is List
        ? rawInformation.map((item) => item.toString()).toList()
        : <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Informasi',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 7),

        if (information.isEmpty)
          const SizedBox.shrink()
        else
          ...information.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // Status layanan di bagian bawah card.
  Widget _buildStatus() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Status Layanan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: _isActive ? _rose : _hint,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                _isActive ? 'Aktif' : 'Nonaktif',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Paket aktif dapat ditampilkan kepada calon pengantin '
          'dan dipilih dalam proses pemesanan.',
          style: TextStyle(
            fontSize: 8,
            color: _hint,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  // Card detail layanan.
  Widget _buildDetailCard() {
    return Container(
      width: double.infinity,
      height: 510,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildServiceImage(),
          const SizedBox(height: 12),
          _buildServiceIdentity(),
          const SizedBox(height: 10),
          _buildDescription(),
          const SizedBox(height: 12),
          _buildInformation(),

          const Spacer(),

          _buildStatus(),
        ],
      ),
    );
  }

  // Tombol edit dan ubah status.
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 33,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Halaman edit layanan belum dibuat'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _rose,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Edit Layanan',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ),
        ),

        const SizedBox(width: 20),

        Expanded(
          child: SizedBox(
            height: 33,
            child: ElevatedButton(
              onPressed: _toggleStatus,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _rose,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                _isActive ? 'Nonaktifkan' : 'Aktifkan',
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF1EE),
      body: Stack(
        children: [
          // Background memenuhi seluruh layar
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.45, 1.0],
                  colors: [
                    Color(0xFFFFF8F6),
                    Color(0xFFFFF4F0),
                    Color(0xFFF3D9D5),
                  ],
                ),
              ),
            ),
          ),

          // Konten halaman
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(23, 12, 23, 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 8),
                  _buildDetailCard(),
                  const SizedBox(height: 9),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
