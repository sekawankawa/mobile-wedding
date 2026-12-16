import 'package:flutter/material.dart';

import '../../models/app_notification.dart';
import '../../models/json.dart';
import '../../services/notification_service.dart';
import '../form/booking_detail_page.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const _rose = Color(0xFFC58A85);
  static const _dark = Color(0xFF493B38);
  static const _hint = Color(0xFFA18F89);

  List<AppNotification> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await NotificationService.list();
      if (mounted) setState(() => _items = items);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _open(int i) async {
    final n = _items[i];
    if (!n.isRead) {
      NotificationService.markRead(n.id);
      setState(() => _items[i] = n.asRead());
    }
    final dealId = n.data['dealId']?.toString();
    if (dealId != null && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookingDetailPage(dealId: dealId)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF1EE),
      appBar: AppBar(
        title: const Text(
          'Notifikasi',
          style: TextStyle(fontFamily: 'PlayfairDisplay', color: _dark),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _dark),
        actions: [
          TextButton(
            onPressed: () async {
              await NotificationService.markAllRead();
              _load();
            },
            child: const Text(
              'Tandai dibaca',
              style: TextStyle(color: _rose, fontSize: 12),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(
                    child: Text(
                      'Belum ada notifikasi.',
                      style: TextStyle(color: _hint),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final n = _items[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _open(i),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: n.isRead
                            ? Colors.white
                            : const Color(0xFFFDF0ED),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.notifications_none,
                            color: n.isRead ? _hint : _rose,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  n.title,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _dark,
                                    fontWeight: n.isRead
                                        ? FontWeight.w400
                                        : FontWeight.w600,
                                  ),
                                ),
                                if (n.body != null)
                                  Text(
                                    n.body!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: _hint,
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  tanggalId(n.createdAt),
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: _hint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
