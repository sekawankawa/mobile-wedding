import 'package:flutter/material.dart';

import '../../models/json.dart';
import '../../services/api_client.dart';
import 'notifications_page.dart';

/// Lonceng notifikasi: titik merah + jumlah belum dibaca dari server,
/// ketuk untuk membuka daftar notifikasi.
class NotificationBell extends StatefulWidget {
  final double size;
  final double iconSize;

  const NotificationBell({super.key, this.size = 40, this.iconSize = 22});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiClient.get('/notifications/unread-count');
      final raw = asMap(res)['count'];
      final count = raw is num ? raw.toInt() : int.tryParse('$raw') ?? 0;
      if (mounted) setState(() => _unread = count);
    } catch (_) {
      // Abaikan: lonceng tetap tampil tanpa lencana.
    }
  }

  Future<void> _open() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsPage()),
    );
    _load(); // perbarui lencana setelah kembali
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _open,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 8)],
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Icon(
              Icons.notifications_none,
              color: const Color(0xFF3D3533),
              size: widget.iconSize,
            ),
            if (_unread > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _unread > 9 ? '9+' : '$_unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
