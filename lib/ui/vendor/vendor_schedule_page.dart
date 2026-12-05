import 'package:flutter/material.dart';

import 'vendor_bottom_navigation.dart';
import 'vendor_booking_page.dart';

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

  DateTime _selectedDate = DateTime(2031, 5, 19);
  DateTime _displayedMonth = DateTime(2031, 5);

  String _selectedFilter = 'Semua';

  final List<String> _filters = [
    'Semua',
    'Disetujui',
    'Menunggu',
    'Alternatif',
  ];

  final List<VendorAgenda> _agendas = [
    VendorAgenda(
      nama: 'Nama Agenda',
      pasangan: 'Deka & Tesa',
      waktu: '10:00 - 11:00 WIB',
      lokasi: 'Di lokasi',
      status: 'Disetujui',
      tanggal: DateTime(2031, 5, 19),
    ),
    VendorAgenda(
      nama: 'Nama Agenda',
      pasangan: 'Deka & Nayla',
      waktu: '12:00 - 13:00 WIB',
      lokasi: 'Di lokasi',
      status: 'Menunggu',
      tanggal: DateTime(2031, 5, 19),
    ),
    VendorAgenda(
      nama: 'Nama Agenda',
      pasangan: 'Deka & Ayu',
      waktu: '14:00 - 15:00 WIB',
      lokasi: 'Di lokasi',
      status: 'Alternatif',
      tanggal: DateTime(2031, 5, 19),
    ),
  ];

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
            number: '19',
            title: 'Agenda Mendatang',
            subtitle: 'Jadwal disetujui',
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _summaryCard(
            number: '09',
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
            setState(() {
              _displayedMonth = DateTime(
                _displayedMonth.year,
                _displayedMonth.month - 1,
              );
            });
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
            setState(() {
              _displayedMonth = DateTime(
                _displayedMonth.year,
                _displayedMonth.month + 1,
              );
            });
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

              final hasAgenda = _agendas.any((agenda) {
                return agenda.tanggal.year == date.year &&
                    agenda.tanggal.month == date.month &&
                    agenda.tanggal.day == date.day;
              });

              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedDate = date;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: selected
                        ? _rose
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
              const Expanded(
                child: Text(
                  'Nama Agenda',
                  style: TextStyle(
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
