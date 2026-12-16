import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/api_client.dart';
import '../../services/plan_service.dart';
import '../bottom_navigation.dart';
import 'detail_layanan_page.dart';
import 'package_recommendation_service.dart';

/// Formatter nominal rupiah dengan pemisah ribuan titik (contoh: 50.000.000).
class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final normalized = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final formatted = _formatDigitsWithDots(normalized);

    final digitsBeforeCursor = newValue.text
        .substring(0, newValue.selection.end.clamp(0, newValue.text.length))
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;

    int cursorOffset = formatted.length;
    if (digitsBeforeCursor == 0) {
      cursorOffset = 0;
    } else {
      int seenDigits = 0;
      for (int i = 0; i < formatted.length; i++) {
        if (formatted[i] != '.') {
          seenDigits++;
          if (seenDigits >= digitsBeforeCursor) {
            cursorOffset = i + 1;
            break;
          }
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }

  static String _formatDigitsWithDots(String digits) {
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);
      final remaining = digits.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }
}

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
  static const Color _borderColor = Color(0xFFECD8D4);
  static const String _serif = 'PlayfairDisplay';

  static const List<String> _themes = [
    'Modern',
    'Minimalis',
    'Tradisional',
    'Rustic',
    'Classic',
    'Outdoor',
  ];

  static const List<String> _venues = [
    'Rumah',
    'Gedung',
    'Hotel',
    'Outdoor',
    'Hybrid',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _guestController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final PackageRecommendationService _recommendationService =
      const PackageRecommendationService();

  String? _selectedTheme;
  String? _selectedVenue;
  AutovalidateMode _autoValidateMode = AutovalidateMode.disabled;

  final bool _hasNotification = true;
  bool _isLoadingPackages = false;
  bool _hasSearched = false;

  List<WeddingPackage> _packages = [];

  int get _budget {
    final value = _budgetController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(value) ?? 0;
  }

  int get _guestCount {
    final value = _guestController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(value) ?? 0;
  }

  @override
  void initState() {
    super.initState();
    _prefillFromPlan();
  }

  Future<void> _prefillFromPlan() async {
    try {
      final p = await PlanService.current();
      if (p == null || !mounted) return;
      final budget = num.tryParse('${p['totalBudget']}') ?? 0;
      final guests = int.tryParse('${p['guestCount']}') ?? 0;
      setState(() {
        if (budget > 0) {
          _budgetController.text = _RupiahInputFormatter._formatDigitsWithDots(
            budget.round().toString(),
          );
        }
        if (guests > 0) _guestController.text = '$guests';
        final v = p['venueType']?.toString();
        if (_venues.contains(v)) _selectedVenue = v;
        final t = p['dreamTheme']?.toString();
        if (_themes.contains(t)) _selectedTheme = t;
        _notesController.text = p['dreamNotes']?.toString() ?? '';
      });
    } catch (_) {}
  }

  Future<void> _onSearchPressed() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _autoValidateMode = AutovalidateMode.onUserInteraction;
    });

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      _showMessage('Mohon lengkapi semua kriteria pencarian dengan benar.');
      return;
    }

    if (_isLoadingPackages) return;
    setState(() => _isLoadingPackages = true);

    try {
      final criteria = PackageSearchCriteria(
        budget: _budget,
        theme: _selectedTheme!,
        guestCount: _guestCount,
        venue: _selectedVenue!,
        notes: _notesController.text.trim(),
      );
      final result = await _recommendationService.searchRecommendations(
        criteria,
      );

      if (!mounted) return;
      setState(() {
        _packages = result;
        _hasSearched = true;
      });
    } on ApiException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (_) {
      if (mounted) _showMessage('Gagal memuat rekomendasi paket.');
    } finally {
      if (mounted) {
        setState(() => _isLoadingPackages = false);
      }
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
          description: package.facilitiesSummary,
          price: package.price,
          imageUrl: package.imageUrl.isEmpty ? null : package.imageUrl,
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

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    String? prefixText,
    String? suffixText,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: _fieldFill,
      hintText: hintText,
      hintStyle: const TextStyle(color: _hint, fontSize: 12),
      prefixIcon: Icon(prefixIcon, color: _rose, size: 18),
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        color: _brown,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      suffixText: suffixText,
      suffixStyle: const TextStyle(color: _hint, fontSize: 12),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _rose, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFC94A4A)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFC94A4A), width: 1.4),
      ),
      errorStyle: const TextStyle(fontSize: 11, color: Color(0xFFC94A4A)),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _brown,
        ),
      ),
    );
  }

  // Form pencarian layanan (4 kriteria + catatan opsional + tombol Cari Rekomendasi Paket).
  Widget _buildSearchForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: _brown.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: _autoValidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _fieldLabel('Anggaran'),
            TextFormField(
              key: const ValueKey('budget_field'),
              controller: _budgetController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _RupiahInputFormatter(),
              ],
              style: const TextStyle(
                color: _textDark,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              decoration: _inputDecoration(
                hintText: 'Contoh: 50.000.000',
                prefixIcon: Icons.account_balance_wallet_outlined,
                prefixText: 'Rp ',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Anggaran wajib diisi';
                }
                if (_budget <= 0) {
                  return 'Nominal anggaran harus lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _fieldLabel('Tema Pernikahan'),
            DropdownButtonFormField<String>(
              key: const ValueKey('theme_dropdown'),
              initialValue: _selectedTheme,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, color: _brown),
              style: const TextStyle(
                color: _textDark,
                fontSize: 13,
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w500,
              ),
              dropdownColor: Colors.white,
              decoration: _inputDecoration(
                hintText: 'Pilih tema pernikahan',
                prefixIcon: Icons.auto_awesome_outlined,
              ),
              items: _themes
                  .map(
                    (theme) => DropdownMenuItem<String>(
                      value: theme,
                      child: Text(theme),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedTheme = value;
                });
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Tema pernikahan wajib dipilih';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _fieldLabel('Jumlah Tamu'),
            TextFormField(
              key: const ValueKey('guest_field'),
              controller: _guestController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                color: _textDark,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              decoration: _inputDecoration(
                hintText: 'Contoh: 150',
                prefixIcon: Icons.people_outline,
                suffixText: 'tamu',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Jumlah tamu wajib diisi';
                }
                final parsed = int.tryParse(value.trim());
                if (parsed == null || parsed <= 0) {
                  return 'Jumlah tamu harus angka positif';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _fieldLabel('Venue'),
            DropdownButtonFormField<String>(
              key: const ValueKey('venue_dropdown'),
              initialValue: _selectedVenue,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, color: _brown),
              style: const TextStyle(
                color: _textDark,
                fontSize: 13,
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w500,
              ),
              dropdownColor: Colors.white,
              decoration: _inputDecoration(
                hintText: 'Pilih venue',
                prefixIcon: Icons.location_city_outlined,
              ),
              items: _venues
                  .map(
                    (venue) => DropdownMenuItem<String>(
                      value: venue,
                      child: Text(venue),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedVenue = value;
                });
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Venue wajib dipilih';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _fieldLabel('Catatan (opsional)'),
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              maxLength: 1000,
              style: const TextStyle(
                color: _textDark,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              decoration: _inputDecoration(
                hintText: 'Hal lain yang kamu impikan',
                prefixIcon: Icons.edit_note_outlined,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                key: const ValueKey('search_recommendations_button'),
                onPressed: _isLoadingPackages ? null : _onSearchPressed,
                icon: _isLoadingPackages
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.search, size: 18),
                label: Text(
                  _isLoadingPackages
                      ? 'Mencari Paket...'
                      : 'Cari Rekomendasi Paket',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _rose,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
            if (package.matchScore > 0) ...[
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

  // Daftar rekomendasi.
  Widget _buildRecommendations() {
    if (!_hasSearched) {
      return _buildEmptyOrInitialState(
        icon: Icons.manage_search_outlined,
        title: 'Siap Mencari Paket Pernikahan',
        subtitle: 'Masukkan anggaran, pilih tema, jumlah tamu, dan venue lalu tekan "Cari Rekomendasi Paket".',
      );
    }

    if (_packages.isEmpty) {
      return _buildEmptyOrInitialState(
        icon: Icons.inventory_2_outlined,
        title: 'Belum ada paket yang sesuai',
        subtitle: 'Tidak ditemukan paket untuk kombinasi anggaran, tema, jumlah tamu, dan venue tersebut. Coba sesuaikan kriteria pencarian Anda.',
      );
    }

    return Column(children: _packages.map(_buildPackageCard).toList());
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
          _navItem(Icons.calendar_month_outlined, 'Rencana', true, () {
            navigateToBottomTab(context, AppRoutes.rencana);
          }),
          _navItem(Icons.chat_bubble_outline, 'Chat', false, () {
            navigateToBottomTab(context, AppRoutes.chat);
          }),
          _navItem(Icons.person_outline, 'User', false, () {
            navigateToBottomTab(context, AppRoutes.user);
          }),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _budgetController.dispose();
    _guestController.dispose();
    _notesController.dispose();
    super.dispose();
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
                              onTap: () {
                                Navigator.pop(context);
                              },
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
                                    'Cari rekomendasi paket sesuai rencana pernikahanmu',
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
                        _buildSearchForm(),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                _hasSearched
                                    ? 'Hasil Rekomendasi (${_packages.length})'
                                    : 'Hasil Rekomendasi',
                                style: const TextStyle(
                                  fontFamily: _serif,
                                  fontSize: 15,
                                  color: _brown,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildRecommendations(),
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
        ],
      ),
    );
  }
}
