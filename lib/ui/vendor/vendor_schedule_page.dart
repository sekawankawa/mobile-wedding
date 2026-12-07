import 'package:flutter/material.dart';

import 'vendor_bottom_navigation.dart';
import 'vendor_booking_page.dart';
import 'vendor_api_service.dart';
import '../../services/api_client.dart';

class VendorAgenda {
  final String nama;
  final String pasangan;
  final String waktu;
  final String lokasi;
  final String status;
  final DateTime tanggal;

  const VendorAgenda({
    required this.nama,
    required this.pasangan,
    required this.waktu,
    required this.lokasi,
    required this.status,
    required this.tanggal,
  });
}

class VendorSchedulePage extends StatefulWidget {
  const VendorSchedulePage({super.key});

  @override
  State<VendorSchedulePage> createState() => _VendorSchedulePageState();
}

class _VendorSchedulePageState extends State<VendorSchedulePage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _pink = Color(0xFFE7B6B0);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);
  static const Color _cream = Color(0xFFFBF1EE);

  DateTime _selectedDate = DateTime.now();
  DateTime _displayedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  bool _isLoading = false;
  String? _errorMessage;

  String _selectedFilter = 'Semua';

  final List<String> _filters = [
    'Semua',
    'Disetujui',
    'Menunggu',
    'Alternatif',
    'Diblokir',
  ];

  final List<VendorAgenda> _agendas = [];

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final month = '${_displayedMonth.year}-${_displayedMonth.month.toString().padLeft(2, '0')}';
      final availability = await VendorApiService.availability(month);
      final response = await ApiClient.get('/vendors/me/bookings?status=all&page=1&limit=100');
      final records = _extractRecords(response);
      final agendas = records.map(_toAgenda).whereType<VendorAgenda>().toList();
      for (final raw in availability) {
        final row = VendorApiService.asMap(raw);
        if (row['status'] == 'blocked') {
          final date = DateTime.tryParse((row['date'] ?? '').toString());
          if (date != null) agendas.add(VendorAgenda(
            nama: 'Tanggal Diblokir',
            pasangan: (row['reason'] ?? 'Tidak tersedia').toString(),
            waktu: 'Tidak ada booking',
            lokasi: 'Tanggal diblokir oleh vendor',
            status: 'Diblokir',
            tanggal: DateTime(date.year, date.month, date.day),
          ));
        }
      }
      agendas.sort((a, b) => a.tanggal.compareTo(b.tanggal));
      if (!mounted) return;
      setState(() { _agendas..clear()..addAll(agendas); _isLoading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _isLoading = false; _errorMessage = 'Gagal memuat jadwal: $e'; });
    }
  }

  Future<void> _toggleBlockedDate(DateTime date) async {
    final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final existing = _agendas.where((a) => a.tanggal.year == date.year && a.tanggal.month == date.month && a.tanggal.day == date.day && a.status == 'Diblokir').toList();
    try {
      if (existing.isNotEmpty) {
        await VendorApiService.unblockDate(dateString);
      } else {
        await VendorApiService.blockDate(dateString);
      }
      await _loadSchedule();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(existing.isNotEmpty ? 'Tanggal berhasil dibuka' : 'Tanggal berhasil diblokir')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengubah ketersediaan: $e')));
    }
  }

  List<dynamic> _extractRecords(dynamic response) {
    dynamic data = response;
    for (var i = 0; i < 4; i++) {
      if (data is Map && data.containsKey('data')) {
        data = data['data'];
      } else {
        break;
      }
    }
    if (data is List) return data;
    if (data is Map) {
      for (final key in ['items', 'results', 'records', 'bookings']) {
        if (data[key] is List) return data[key] as List;
      }
    }
    return const [];
  }

  VendorAgenda? _toAgenda(dynamic item) {
    if (item is! Map) return null;
    final map = Map<String, dynamic>.from(item);
    final dateValue = map['eventDate'] ??
        map['event_date'] ??
        map['weddingDate'] ??
        map['date'];
    final date = _parseDate(dateValue);
    if (date == null) return null;

    final rawStatus = (map['status'] ?? '').toString().toLowerCase();
    String status;
    if (rawStatus == 'pending' || rawStatus == 'waiting') {
      status = 'Menunggu';
    } else if (rawStatus == 'accepted' || rawStatus == 'confirmed' ||
        rawStatus == 'active' || rawStatus == 'completed') {
      status = 'Disetujui';
    } else {
      status = 'Alternatif';
    }

    final couple = map['couple'] ?? map['customerName'] ??
        map['customer'] ?? map['userName'] ?? 'Pelanggan';
    final coupleName = couple is Map
        ? (couple['name'] ?? couple['fullName'] ?? 'Pelanggan').toString()
        : couple.toString();

    final package = (map['packageName'] ?? map['serviceName'] ??
        map['name'] ?? 'Booking Wedding').toString();
    final timeValue = map['eventTime'] ?? map['time'] ?? map['startTime'];
    final time = timeValue == null || timeValue.toString().isEmpty
        ? 'Waktu belum tersedia'
        : '${timeValue.toString()} WIB';
    final location = (map['location'] ?? map['address'] ??
        'Lokasi belum tersedia').toString();

    return VendorAgenda(
      nama: package,
      pasangan: coupleName,
      waktu: time,
      lokasi: location,
      status: status,
      tanggal: DateTime(date.year, date.month, date.day),
    );
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  List<VendorAgenda> get _filteredAgendas {
    return _agendas.where((agenda) {
      final sameDate =
          agenda.tanggal.year == _selectedDate.year &&
          agenda.tanggal.month == _selectedDate.month &&
          agenda.tanggal.day == _selectedDate.day;

      final sameStatus =
          _selectedFilter == 'Semua' || agenda.status == _selectedFilter;

      return sameDate && sameStatus;
    }).toList();
  }

  final List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),

                      const SizedBox(height: 18),

                      _buildSummaryCards(),

                      const SizedBox(height: 12),

                      _buildMonthNavigation(),

                      const SizedBox(height: 8),

                      _buildCalendar(),

                      const SizedBox(height: 8),

                      _buildAgendaTitle(),

                      const SizedBox(height: 8),

                      _buildFilterChips(),

                      const SizedBox(height: 8),

                      _buildAgendaList(),
                    ],
                  ),
                ),
              ),

              VendorBottomNavigation(
                selectedIndex: 2,
                onTap: (index) {
                  if (index == 0) {
                    Navigator.pop(context);
                  } else if (index == 1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VendorBookingPage(),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header halaman
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back, color: _dark),
            ),

            const SizedBox(width: 4),

            const Text(
              'Jadwal',
              style: TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontSize: 22,
                color: _dark,
              ),
            ),
          ],
        ),

        const Padding(
          padding: EdgeInsets.only(left: 14),
          child: Text(
            'Kelola agenda dan janji temu pelanggan',
            style: TextStyle(fontSize: 10, color: _hint),
          ),
        ),
      ],
    );
  }

  // Kartu ringkasan agenda
  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            number: _agendas.where((a) => a.status == 'Disetujui').length.toString().padLeft(2, '0'),
            title: 'Agenda Mendatang',
            subtitle: 'Jadwal disetujui',
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _summaryCard(
            number: _agendas.where((a) => a.status == 'Menunggu').length.toString().padLeft(2, '0'),
            title: 'Perlu Respons',
            subtitle: 'Permintaan jadwal',
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String number,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 5, 8, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 24,
              height: 1,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 5),

          Text(title, style: const TextStyle(fontSize: 11, color: _rose)),

          Text(subtitle, style: const TextStyle(fontSize: 8, color: _hint)),
        ],
      ),
    );
  }

  // Navigasi bulan
  Widget _buildMonthNavigation() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          onPressed: () {
            setState(() { _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1); });
            _loadSchedule();
          },
          icon: const Icon(Icons.chevron_left, size: 25, color: _dark),
        ),

        Text(
          '${_monthNames[_displayedMonth.month - 1]} '
          '${_displayedMonth.year}',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: _dark,
          ),
        ),

        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          onPressed: () {
            setState(() { _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1); });
            _loadSchedule();
          },
          icon: const Icon(Icons.chevron_right, size: 25, color: _dark),
        ),
      ],
    );
  }

  // Kalender bulanan
  Widget _buildCalendar() {
    final firstDay = DateTime(_displayedMonth.year, _displayedMonth.month, 1);

    final daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;

    // Kalender dimulai dari Senin
    final offset = firstDay.weekday - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(5, 8, 5, 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text('Sen', style: TextStyle(fontSize: 10, color: _dark)),
              Text('Sel', style: TextStyle(fontSize: 10, color: _dark)),
              Text('Rab', style: TextStyle(fontSize: 10, color: _dark)),
              Text('Kam', style: TextStyle(fontSize: 10, color: _dark)),
              Text('Jum', style: TextStyle(fontSize: 10, color: _dark)),
              Text('Sab', style: TextStyle(fontSize: 10, color: _dark)),
              Text('Min', style: TextStyle(fontSize: 10, color: _dark)),
            ],
          ),

          const SizedBox(height: 5),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 42,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.2,
            ),
            itemBuilder: (context, index) {
              final day = index - offset + 1;

              if (day < 1 || day > daysInMonth) {
                return const SizedBox();
              }

              final date = DateTime(
                _displayedMonth.year,
                _displayedMonth.month,
                day,
              );

              final selected =
                  date.year == _selectedDate.year &&
                  date.month == _selectedDate.month &&
                  date.day == _selectedDate.day;

              final dayAgendas = _agendas.where((agenda) =>
                agenda.tanggal.year == date.year && agenda.tanggal.month == date.month && agenda.tanggal.day == date.day).toList();
              final hasAgenda = dayAgendas.isNotEmpty;
              final isBlocked = dayAgendas.any((agenda) => agenda.status == 'Diblokir');

              return InkWell(
                onTap: () {
                  setState(() { _selectedDate = date; });
                },
                onLongPress: () => _toggleBlockedDate(date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: selected
                        ? _rose
                        : isBlocked
                        ? _hint
                        : hasAgenda
                        ? _pink
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 10,
                        color: selected || hasAgenda ? Colors.white : _dark,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Judul daftar agenda berdasarkan tanggal
  Widget _buildAgendaTitle() {
    return Text(
      'Agenda - ${_selectedDate.day} '
      '${_monthNames[_selectedDate.month - 1]} '
      '${_selectedDate.year}',
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.bold,
        color: _dark,
      ),
    );
  }

  // Filter status agenda
  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final selected = _selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 5),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: selected ? _rose : _pink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  filter,
                  style: const TextStyle(fontSize: 9, color: Colors.white),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Daftar agenda
  Widget _buildAgendaList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(color: _rose, strokeWidth: 2),
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          children: [
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: _hint),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loadSchedule,
              child: const Text('Coba Lagi', style: TextStyle(color: _rose)),
            ),
          ],
        ),
      );
    }

    if (_filteredAgendas.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: const Text(
          'Tidak ada agenda pada tanggal ini',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, color: _hint),
        ),
      );
    }

    return Column(
      children: _filteredAgendas.map((agenda) {
        return _buildAgendaCard(agenda);
      }).toList(),
    );
  }

  // Kartu agenda
  Widget _buildAgendaCard(VendorAgenda agenda) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  agenda.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: _dark,
                  ),
                ),
              ),

              Text(
                agenda.status,
                style: TextStyle(
                  fontSize: 9,
                  color: agenda.status == 'Disetujui'
                      ? _rose
                      : agenda.status == 'Menunggu'
                      ? _hint
                      : _pink,
                ),
              ),
            ],
          ),

          const SizedBox(height: 3),

          Text(
            agenda.pasangan,
            style: const TextStyle(fontSize: 9, color: _dark),
          ),

          const SizedBox(height: 3),

          Text(
            agenda.waktu,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: _dark,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            agenda.lokasi,
            style: const TextStyle(fontSize: 8, color: _hint),
          ),
        ],
      ),
    );
  }
}
