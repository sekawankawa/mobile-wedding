import 'package:flutter/material.dart';

import '../../services/api_client.dart';

/// Bottom sheet ulasan vendor. Mengirim POST /reviews {dealId, rating, comment}.
/// Mengembalikan true jika ulasan berhasil dikirim (atau sudah pernah diulas).
Future<bool> showReviewSheet(BuildContext context, {required String dealId}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ReviewSheet(dealId: dealId),
  );
  return result ?? false;
}

class _ReviewSheet extends StatefulWidget {
  final String dealId;
  const _ReviewSheet({required this.dealId});

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF493B38);
  static const Color _hint = Color(0xFFA18F89);

  final _comment = TextEditingController();
  int _rating = 0;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      setState(() => _error = 'Pilih rating 1–5 bintang.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final comment = _comment.text.trim();
      await ApiClient.post('/reviews', body: {
        'dealId': widget.dealId,
        'rating': _rating,
        if (comment.isNotEmpty) 'comment': comment,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terima kasih, ulasan terkirim.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 409) {
        // Sudah diulas sebelumnya.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
        Navigator.pop(context, true);
        return;
      }
      setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal mengirim ulasan. Periksa koneksi.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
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
              const SizedBox(height: 14),
              const Text(
                'Beri Ulasan Vendor',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontSize: 18,
                  color: _dark,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final filled = i < _rating;
                  return IconButton(
                    onPressed: _sending ? null : () => setState(() => _rating = i + 1),
                    icon: Icon(
                      filled ? Icons.star : Icons.star_border,
                      color: filled ? const Color(0xFFE0A93B) : _hint,
                      size: 34,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _comment,
                maxLines: 4,
                maxLength: 1000,
                enabled: !_sending,
                decoration: InputDecoration(
                  hintText: 'Ceritakan pengalamanmu (opsional)',
                  hintStyle: const TextStyle(fontSize: 12, color: _hint),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 4),
                Text(_error!, style: const TextStyle(fontSize: 11, color: Colors.red)),
              ],
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _sending ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _rose,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(_sending ? 'Mengirim...' : 'Kirim Ulasan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}