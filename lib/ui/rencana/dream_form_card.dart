import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/api_client.dart';
import '../../services/plan_service.dart';
import '../pencarian/pencarian_page.dart';

/// Formatter nominal rupiah dengan titik ribuan (contoh: 50.000.000).
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    final normalized = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final formatted = formatDigitsWithDots(normalized);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static String formatDigitsWithDots(String digits) {
    final b = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      b.write(digits[i]);
      final remaining = digits.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) b.write('.');
    }
    return b.toString();
  }
}

class DreamFormCard extends StatefulWidget {
  final VoidCallback? onSaved;
  const DreamFormCard({super.key, this.onSaved});

  @override
  State<DreamFormCard> createState() => _DreamFormCardState();
}

class _DreamFormCardState extends State<DreamFormCard> {
  static const _rose = Color(0xFFC58A85);
  static const _brown = Color(0xFF8A5A55);
  static const _textDark = Color(0xFF3D3533);
  static const _hint = Color(0xFF9A8F8D);
  static const _fill = Color(0xFFFDF8F7);
  static const _border = Color(0xFFECD8D4);
  static const _serif = 'PlayfairDisplay';

  static const _themes = [
    'Modern',
    'Minimalis',
    'Tradisional',
    'Rustic',
    'Classic',
    'Outdoor',
  ];
  static const _venues = ['Rumah', 'Gedung', 'Hotel', 'Outdoor', 'Hybrid'];

  final _formKey = GlobalKey<FormState>();
  final _budgetC = TextEditingController();
  final _guestC = TextEditingController();
  final _notesC = TextEditingController();
  String? _theme;
  String? _venue;
  AutovalidateMode _auto = AutovalidateMode.disabled;
  bool _saving = false;
  bool _saved = false;

  int get _budget =>
      int.tryParse(_budgetC.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  int get _guests =>
      int.tryParse(_guestC.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    try {
      final p = await PlanService.current();
      if (p == null || !mounted) return;
      final budget = num.tryParse('${p['totalBudget']}') ?? 0;
      final guests = int.tryParse('${p['guestCount']}') ?? 0;
      setState(() {
        if (budget > 0) {
          _budgetC.text = RupiahInputFormatter.formatDigitsWithDots(
            budget.round().toString(),
          );
        }
        if (guests > 0) _guestC.text = '$guests';
        final v = p['venueType']?.toString();
        if (_venues.contains(v)) _venue = v;
        final t = p['dreamTheme']?.toString();
        if (_themes.contains(t)) _theme = t;
        _notesC.text = p['dreamNotes']?.toString() ?? '';
        _saved = budget > 0 && _theme != null;
      });
    } catch (_) {}
  }

  void _say(String m) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(m),
      backgroundColor: _brown,
      behavior: SnackBarBehavior.floating,
    ),
  );

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _auto = AutovalidateMode.onUserInteraction);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return _say('Lengkapi data impian pernikahan dengan benar.');
    }
    setState(() => _saving = true);
    try {
      await PlanService.saveDream(
        budget: _budget,
        guests: _guests,
        venue: _venue!,
        theme: _theme!,
        notes: _notesC.text.trim(),
      );
      if (!mounted) return;
      setState(() => _saved = true);
      _say('Impian pernikahan disimpan. Rekomendasi AI sudah diperbarui.');
      widget.onSaved?.call();
    } on ApiException catch (e) {
      if (mounted) _say(e.message);
    } catch (_) {
      if (mounted) _say('Gagal menyimpan impian pernikahan.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _dec(
    String hint,
    IconData icon, {
    String? prefixText,
    String? suffixText,
  }) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecoration(
      filled: true,
      fillColor: _fill,
      hintText: hint,
      hintStyle: const TextStyle(color: _hint, fontSize: 12),
      prefixIcon: Icon(icon, color: _rose, size: 18),
      prefixText: prefixText,
      suffixText: suffixText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: b(_border),
      enabledBorder: b(_border),
      focusedBorder: b(_rose, 1.4),
      errorBorder: b(const Color(0xFFC94A4A)),
      focusedErrorBorder: b(const Color(0xFFC94A4A), 1.4),
      errorStyle: const TextStyle(fontSize: 11, color: Color(0xFFC94A4A)),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      t,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: _brown,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    const fieldStyle = TextStyle(
      color: _textDark,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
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
        autovalidateMode: _auto,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Impian Pernikahan',
              style: TextStyle(fontFamily: _serif, fontSize: 15, color: _brown),
            ),
            const SizedBox(height: 2),
            const Text(
              'Dipakai AI untuk merekomendasikan paket & layanan yang cocok.',
              style: TextStyle(fontSize: 10, color: _hint),
            ),
            const SizedBox(height: 14),
            _label('Anggaran'),
            TextFormField(
              key: const ValueKey('budget_field'),
              controller: _budgetC,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                RupiahInputFormatter(),
              ],
              style: fieldStyle,
              decoration: _dec(
                'Contoh: 50.000.000',
                Icons.account_balance_wallet_outlined,
                prefixText: 'Rp ',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'Anggaran wajib diisi';
                if (_budget <= 0) return 'Nominal anggaran harus lebih dari 0';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _label('Tema Pernikahan'),
            DropdownButtonFormField<String>(
              key: ValueKey('theme_$_theme'),
              initialValue: _theme,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, color: _brown),
              style: fieldStyle.copyWith(fontFamily: 'Montserrat'),
              dropdownColor: Colors.white,
              decoration: _dec(
                'Pilih tema pernikahan',
                Icons.auto_awesome_outlined,
              ),
              items: _themes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _theme = v),
              validator: (v) => (v == null || v.isEmpty)
                  ? 'Tema pernikahan wajib dipilih'
                  : null,
            ),
            const SizedBox(height: 12),
            _label('Jumlah Tamu'),
            TextFormField(
              key: const ValueKey('guest_field'),
              controller: _guestC,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: fieldStyle,
              decoration: _dec(
                'Contoh: 150',
                Icons.people_outline,
                suffixText: 'tamu',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'Jumlah tamu wajib diisi';
                final n = int.tryParse(v.trim());
                if (n == null || n <= 0)
                  return 'Jumlah tamu harus angka positif';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _label('Venue'),
            DropdownButtonFormField<String>(
              key: ValueKey('venue_$_venue'),
              initialValue: _venue,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, color: _brown),
              style: fieldStyle.copyWith(fontFamily: 'Montserrat'),
              dropdownColor: Colors.white,
              decoration: _dec('Pilih venue', Icons.location_city_outlined),
              items: _venues
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _venue = v),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Venue wajib dipilih' : null,
            ),
            const SizedBox(height: 12),
            _label('Catatan (opsional)'),
            TextFormField(
              controller: _notesC,
              maxLines: 2,
              maxLength: 1000,
              style: fieldStyle,
              decoration: _dec(
                'Hal lain yang kamu impikan',
                Icons.edit_note_outlined,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                key: const ValueKey('save_dream_button'),
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _rose,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Simpan Impian',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            if (_saved) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PencarianPage()),
                  ),
                  icon: const Icon(Icons.auto_awesome, size: 15),
                  label: const Text(
                    'Lihat Rekomendasi AI',
                    style: TextStyle(fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _rose,
                    side: const BorderSide(color: _rose),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _budgetC.dispose();
    _guestC.dispose();
    _notesC.dispose();
    super.dispose();
  }
}
