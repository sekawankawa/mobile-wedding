
import 'package:flutter/material.dart';
import 'vendor_booking_page.dart';

class VendorDetailBookingPage extends StatelessWidget {
  final Booking booking;

  const VendorDetailBookingPage({
    super.key,
    required this.booking,
  });

  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);
  static const Color _cream = Color(0xFFFBF1EE);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF8F6),
              Color(0xFFFFF4F0),
              Color(0xFFF3D9D5),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    10,
                    20,
                    20,
                  ),
                  child: _buildDetailContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header halaman
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(
              Icons.arrow_back,
              color: _dark,
            ),
          ),
          const SizedBox(width: 4),
          const Text(
            'Detail Booking',
            style: TextStyle(
              fontFamily: 'PlayfairDisplay',
              fontSize: 22,
              color: _dark,
            ),
          ),
        ],
      ),
    );
  }

  // Kartu utama detail booking
  Widget _buildDetailContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBookingIdentity(),

          const SizedBox(height: 14),

          _buildCustomerSection(),

          const SizedBox(height: 14),

          _buildServiceSection(),

          const SizedBox(height: 14),

          _buildEventSection(),

          const SizedBox(height: 14),

          _buildCustomerNote(),

          const SizedBox(height: 14),

          _buildPaymentSection(),

          const SizedBox(height: 24),

          _buildActionButtons(),
        ],
      ),
    );
  }

  // Nomor booking dan nama pasangan
  Widget _buildBookingIdentity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              booking.kode,
              style: const TextStyle(
                fontSize: 10,
                color: _rose,
              ),
            ),
            const Text(
              'Diajukan 19 Januari 2031',
              style: TextStyle(
                fontSize: 8,
                color: _hint,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          'Deka & Nayla',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),

        const SizedBox(height: 6),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: _rose,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            booking.status,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  // Informasi calon pengantin
  Widget _buildCustomerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Informasi Calon Pengantin'),

        const SizedBox(height: 8),

        Row(
          children: [
            const Icon(
              Icons.people_outline,
              size: 32,
              color: _dark,
            ),

            const SizedBox(width: 12),

            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nayla zalfa & Aurelio Deca',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    '085810271033',
                    style: TextStyle(fontSize: 9),
                  ),
                  Text(
                    'nayla@gmail.com',
                    style: TextStyle(fontSize: 9),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Detail layanan yang dipesan
  Widget _buildServiceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Detail pesanan'),

        const SizedBox(height: 8),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.image_outlined,
                color: Colors.white,
                size: 28,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.layanan,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 3),

                  const Text(
                    'Detail singkat',
                    style: TextStyle(fontSize: 9),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    booking.harga,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        _detailRow('Jumlah tamu', '1000 pax'),
        _detailRow('Jenis venue', 'Hotel'),
      ],
    );
  }

  // Informasi acara
  Widget _buildEventSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: Color(0xFFE8DAD7)),

        _sectionTitle('Informasi Acara'),

        const SizedBox(height: 8),

        _detailRow('Tanggal acara', booking.tanggal),
        _detailRow('Waktu acara', '07:00 - 18:00 WIB'),
        _detailRow('Lokasi', booking.lokasi),
      ],
    );
  }

  // Catatan dari pelanggan
  Widget _buildCustomerNote() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: Color(0xFFE8DAD7)),

        _sectionTitle('Catatan dari pelanggan'),

        const SizedBox(height: 8),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'Kami berharap dekorasi menggunakan nuansa '
            'dusty rose dan champagne.',
            style: TextStyle(
              fontSize: 10,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  // Informasi pembayaran
  Widget _buildPaymentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: Color(0xFFE8DAD7)),

        _sectionTitle('Informasi pembayaran'),

        const SizedBox(height: 8),

        _detailRow('Total pesanan', booking.harga),

        const SizedBox(height: 5),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Status pembayaran',
              style: TextStyle(fontSize: 10),
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE7B6B0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Belum Dibayar',
                style: TextStyle(
                  fontSize: 8,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Tombol tindakan vendor
  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 38,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: _rose,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Setujui Tanggal',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),

        const SizedBox(height: 8),

        _outlinedButton('Tolak Tanggal'),

        const SizedBox(height: 8),

        _outlinedButton('Hubungi Pelanggan'),
      ],
    );
  }

  // Tombol outline
  Widget _outlinedButton(String text) {
    return SizedBox(
      width: double.infinity,
      height: 38,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          foregroundColor: _rose,
          side: const BorderSide(color: _rose),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }

  // Judul setiap bagian
  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }

  // Baris informasi kiri dan kanan
  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 10),
            ),
          ),

          const SizedBox(width: 10),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
