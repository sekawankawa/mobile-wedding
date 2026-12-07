import 'package:flutter/material.dart';

import '../../services/api_client.dart';

import 'detail_booking_page.dart';
import 'vendor_bottom_navigation.dart';
import 'vendor_home_page.dart';
import 'vendor_schedule_page.dart';
import '../home/chat_page.dart';

class Booking {
  final String id;
  final String statusCode;
  final String kode;
  final String namaPelanggan;
  final String layanan;
  final String tanggal;
  final String lokasi;
  final String harga;
  final String status;
  final String jumlahTamu;
  final String dibuatPada;

  Booking({
    this.id = '',
    this.statusCode = '',
    required this.kode,
    required this.namaPelanggan,
    required this.layanan,
    required this.tanggal,
    required this.lokasi,
    required this.harga,
    required this.status,
    this.jumlahTamu = '-',
    this.dibuatPada = '-',
  });
}

class VendorBookingPage extends StatefulWidget {
  const VendorBookingPage({super.key});

  @override
  State<VendorBookingPage> createState() => _VendorBookingPageState();
}

class _VendorBookingPageState extends State<VendorBookingPage> {
  // Warna utama Wedding+
  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);

  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Semua';
  final List<Booking> _bookingList = [];
  bool _isLoading = true;
  String? _errorMessage;

  String get _apiStatus {
    switch (_selectedFilter) {
      case 'Perlu Tindakan':
        return 'pending';
      case 'Diproses':
        return 'active';
      case 'Selesai':
        return 'completed';
      default:
        return 'all';
    }
  }

  List<Booking> get _filteredBookings {
    final keyword = _searchController.text.trim().toLowerCase();
    if (keyword.isEmpty) return _bookingList;
    return _bookingList.where((booking) {
      return booking.namaPelanggan.toLowerCase().contains(keyword) ||
          booking.kode.toLowerCase().contains(keyword) ||
          booking.layanan.toLowerCase().contains(keyword);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await ApiClient.get(
        '/vendors/me/bookings?status=$_apiStatus&page=1&limit=100',
      );
      final rows = _extractBookingRows(response);
      final bookings = rows
          .whereType<Map>()
          .map((row) => _bookingFromJson(Map<String, dynamic>.from(row)))
          .toList();

      if (!mounted) return;
      setState(() {
        _bookingList
          ..clear()
          ..addAll(bookings);
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat booking. Periksa koneksi backend.';
        _isLoading = false;
      });
    }
  }

  List<dynamic> _extractBookingRows(dynamic response) {
    if (response is List) return response;
    if (response is Map) {
      // Mendukung bentuk hasil paginate: {items: []}, {data: []},
      // atau {data: {items: []}}.
      final items = response['items'] ??
          response['results'] ??
          response['data'] ??
          response['records'];
      if (items is List) return items;
      if (items is Map) {
        final nested = items['items'] ?? items['data'] ?? items['results'];
        if (nested is List) return nested;
      }
    }
    return const [];
  }

  Booking _bookingFromJson(Map<String, dynamic> json) {
    final statusCode = (json['status'] ?? '').toString().toLowerCase();
    final eventDate = (json['eventDate'] ?? '').toString();
    final eventDay = eventDate.length >= 10 ? eventDate.substring(0, 10) : eventDate;
    final isPast = eventDay.isNotEmpty &&
        eventDay.compareTo(DateTime.now().toIso8601String().substring(0, 10)) < 0;

    String displayStatus;
    if (statusCode == 'pending') {
      displayStatus = 'Perlu Tindakan';
    } else if (statusCode == 'accepted' || statusCode == 'confirmed') {
      displayStatus = statusCode == 'confirmed' && isPast
          ? 'Selesai'
          : 'Diproses';
    } else if (statusCode == 'rejected') {
      displayStatus = 'Ditolak';
    } else if (statusCode == 'cancelled') {
      displayStatus = 'Dibatalkan';
    } else {
      displayStatus = statusCode.isEmpty ? 'Tidak diketahui' : statusCode;
    }

    return Booking(
      id: (json['id'] ?? '').toString(),
      statusCode: statusCode,
      kode: (json['bookingCode'] ?? 'Booking').toString(),
      namaPelanggan: (json['couple'] ?? 'Pelanggan').toString(),
      layanan: (json['packageName'] ?? 'Paket / layanan Wedding+').toString(),
      tanggal: eventDay.isEmpty ? '-' : eventDay,
      // Endpoint list vendor belum mengembalikan alamat/lokasi acara.
      lokasi: 'Lokasi belum tersedia',
      harga: _formatRupiah(json['amount']),
      status: displayStatus,
      jumlahTamu: (json['guestCount'] ?? '-').toString(),
      dibuatPada: (json['createdAt'] ?? '-').toString(),
    );
  }

  String _formatRupiah(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return 'Rp 0';
    final numeric = num.tryParse(value.toString()) ?? 0;
    final digits = numeric.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return 'Rp ${buffer.toString()}';
  }

  void _selectFilter(String label) {
    if (_selectedFilter == label) return;
    setState(() {
      _selectedFilter = label;
    });
    _loadBookings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Menggunakan font yang sudah terdaftar di pubspec.yaml.
  static const String _serif = 'Montserrat';

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'PlayfairDisplay',
        fontSize: 14,
        color: Color(0xFF3D3533),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFF0DCD8)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {});
        },
        style: const TextStyle(fontSize: 11, color: Color(0xFF3D3533)),
        decoration: InputDecoration(
          hintText: 'Cari nama pelanggan atau kode booking...',
          hintStyle: const TextStyle(fontSize: 9, color: Color(0xFF9A8985)),
          prefixIcon: const Icon(
            Icons.search,
            size: 18,
            color: Color(0xFF8A5A55),
          ),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close, size: 16, color: _hint),
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  Widget _buildFilterButton(String label) {
    final bool isSelected = _selectedFilter == label;

    return GestureDetector(
      onTap: () => _selectFilter(label),
      child: Container(
        margin: const EdgeInsets.only(right: 7),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFEFEC) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? const Color(0xFFE7B6B0) : Colors.white,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isSelected
                ? const Color(0xFFC58A85)
                : const Color(0xFF3D3533),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterButton('Semua'),
          _buildFilterButton('Perlu Tindakan'),
          _buildFilterButton('Diproses'),
          _buildFilterButton('Selesai'),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    Color statusColor;
    Color statusBackground;

    switch (booking.status) {
      case 'Perlu Tindakan':
        statusColor = const Color(0xFFC58A85);
        statusBackground = const Color(0xFFFFEFEC);
        break;
      case 'Diproses':
        statusColor = const Color(0xFFB28A45);
        statusBackground = const Color(0xFFFFF5DF);
        break;
      case 'Selesai':
        statusColor = const Color(0xFF638B70);
        statusBackground = const Color(0xFFEAF4EC);
        break;
      default:
        statusColor = _hint;
        statusBackground = Colors.grey.shade100;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kode booking dan status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                booking.kode,
                style: const TextStyle(
                  fontSize: 10,
                  color: _hint,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  booking.status,
                  style: TextStyle(
                    fontSize: 9,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Nama pelanggan
          Text(
            booking.namaPelanggan,
            style: const TextStyle(
              fontFamily: _serif,
              fontSize: 15,
              color: _dark,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          // Nama layanan
          Text(
            booking.layanan,
            style: const TextStyle(fontSize: 11, color: _hint),
          ),

          const SizedBox(height: 12),

          // Tanggal
          Row(
            children: [
              const Icon(Icons.calendar_month_outlined, size: 14, color: _rose),
              const SizedBox(width: 6),
              Text(
                booking.tanggal,
                style: const TextStyle(fontSize: 10, color: _dark),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Lokasi
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: _rose),
              const SizedBox(width: 6),
              Text(
                booking.lokasi,
                style: const TextStyle(fontSize: 10, color: _dark),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(height: 1, color: Color(0xFFF2E8E5)),

          const SizedBox(height: 10),

          // Harga dan tombol detail
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Harga',
                    style: TextStyle(fontSize: 9, color: _hint),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    booking.harga,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _dark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return VendorDetailBookingPage(booking: booking);
                      },
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _rose,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Lihat Detail',
                  style: TextStyle(fontSize: 9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookingList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 35),
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFFC58A85),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            const Icon(Icons.cloud_off_outlined, color: Color(0xFFC58A85), size: 28),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: Color(0xFF9A8985)),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _loadBookings,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    final bookings = _filteredBookings;

    if (bookings.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: Text(
            'Booking tidak ditemukan',
            style: TextStyle(fontSize: 11, color: Color(0xFF9A8985)),
          ),
        ),
      );
    }

    return Column(
      children: bookings.map((booking) {
        return _buildBookingCard(booking);
      }).toList(),
    );
  }

  void _updateBookingStatus(Booking booking, String status) {
    // Backend vendor-dashboard saat ini hanya menyediakan GET booking.
    // Jangan mengubah status secara lokal seolah-olah tersimpan di database.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Endpoint perubahan status booking belum tersedia di backend.',
        ),
      ),
    );
  }

  void _showBookingDetail(Booking booking) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.only(top: 40),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6DAD7),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Detail Booking',
                    style: TextStyle(
                      fontFamily: _serif,
                      fontSize: 19,
                      color: _dark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _detailRow('Kode', booking.kode),
                  _detailRow('Pelanggan', booking.namaPelanggan),
                  _detailRow('Layanan', booking.layanan),
                  _detailRow('Tanggal', booking.tanggal),
                  _detailRow('Lokasi', booking.lokasi),
                  _detailRow('Total', booking.harga),
                  _detailRow('Status', booking.status),
                  const SizedBox(height: 18),
                  if (booking.status == 'Perlu Tindakan' ||
                      booking.status == 'Diproses')
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8F6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFF0DCD8)),
                      ),
                      child: const Text(
                        'Status booking sudah diambil dari backend. Fitur menerima atau menyelesaikan booking perlu endpoint perubahan status dari backend.',
                        style: TextStyle(fontSize: 10, color: _hint),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: _hint),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: _dark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Baris judul dan tombol kembali
        Row(
          children: [
            IconButton(
              onPressed: () {
                Navigator.of(context).maybePop();
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.reply_outlined, color: _dark, size: 25),
            ),

            const SizedBox(width: 15),

            const Text(
              'Booking',
              style: TextStyle(
                fontFamily: _serif,
                fontSize: 23,
                color: Colors.black,
              ),
            ),
          ],
        ),

        // Subtitle
        const Padding(
          padding: EdgeInsets.only(left: 16, top: 5),
          child: Text(
            'Kelola pemesanan pelanggan Anda',
            style: TextStyle(fontSize: 10, color: _hint),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String number,
    required String title,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              number,
              style: const TextStyle(
                fontSize: 24,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 1),

            Text(
              title,
              style: const TextStyle(fontSize: 11, color: Color(0xFFC58A85)),
            ),

            Text(
              subtitle,
              style: const TextStyle(fontSize: 8, color: Color(0xFF9A8985)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection() {
    final total = _bookingList.length;
    final perluTindakan = _bookingList
        .where((booking) => booking.status == 'Perlu Tindakan')
        .length;

    return Row(
      children: [
        _buildSummaryCard(
          number: total.toString().padLeft(2, '0'),
          title: 'Total Booking',
          subtitle: 'Seluruh Pemesanan',
        ),

        const SizedBox(width: 12),

        _buildSummaryCard(
          number: perluTindakan.toString().padLeft(2, '0'),
          title: 'Perlu Tindakan',
          subtitle: 'Menunggu respons Anda',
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
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 17),
                        _buildSummarySection(),
                        const SizedBox(height: 20),
                        _buildSectionTitle('Daftar Booking'),
                        const SizedBox(height: 10),
                        _buildSearchField(),
                        const SizedBox(height: 12),
                        _buildFilters(),
                        const SizedBox(height: 15),
                        _buildBookingList(),
                      ],
                    ),
                  ),
                ),
                VendorBottomNavigation(
                  selectedIndex: 1,
                  onTap: (index) {
                    if (index == 0) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const VendorHomePage(),
                        ),
                      );
                    } else if (index == 2) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const VendorSchedulePage(),
                        ),
                      );
                    } else if (index == 3) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPage()));
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
