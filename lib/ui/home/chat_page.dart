import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../bottom_navigation.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/chat_socket.dart';
import '../vendor/vendor_bottom_navigation.dart';
import '../vendor/vendor_navigation.dart';
import 'detail_chat_page.dart';
import '../asisten/asisten_page.dart';


class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  static const Color _rose = Color(0xFFC58A85);
  static const Color _pink = Color(0xFFE7B6B0);
  static const Color _textDark = Color(0xFF3D3533);
  static const Color _brown = Color(0xFF8A5A55);
  static const Color _hint = Color(0xFF9A8985);
  static const String _serif = 'PlayfairDisplay';

  final TextEditingController _searchController = TextEditingController();


  bool _isVendor = false;
  final ChatSocket _socket = ChatSocket();
  Timer? _refreshDebounce;

  List<_ChatConversation> _conversations = [];

  bool _isLoading = false;
  String? _errorMessage;

  String _selectedFilter = 'Semua';

  final List<String> _filters = ['Semua', 'Belum dibaca', 'Vendor'];

  @override
  void initState() {
    super.initState();
    _loadRole();
    _fetchConversations();
    _connectSocket();
  }

  /// Vendor memakai navigasi bawah vendor (bukan navigasi user) dan melihat
  /// nama pelanggan/rencana, bukan nama tokonya sendiri.
  Future<void> _loadRole() async {
    final role = await AuthService.currentRole();
    if (!mounted) return;
    final vendor = role == 'vendor';
    if (vendor != _isVendor) {
      setState(() => _isVendor = vendor);
      _fetchConversations(silent: true);
    }
  }

  /// Dengarkan `conversation:updated` supaya daftar chat (pesan terakhir & badge)
  /// ikut berubah tanpa harus refresh manual.
  Future<void> _connectSocket() async {
    await _socket.connect(
      onMessage: (_) {},
      onRead: (_) {},
      onPresence: (_, __) {},
      onTyping: (_) {},
      onConversationUpdated: (_) => _scheduleRefresh(),
      onReconnect: _scheduleRefresh, // ambil yang terlewat saat koneksi putus
    );
  }

  void _scheduleRefresh() {
    _refreshDebounce?.cancel();
    _refreshDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _fetchConversations(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshDebounce?.cancel();
    _socket.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // TODO BACKEND 4:
  // MENGAMBIL DAFTAR PERCAKAPAN DARI BACKEND (HTTP GET)
  //
  // Asumsi response:
  // {
  //   "data": [
  //     {
  //       "id": 1,
  //       "name": "The Royale Hall",
  //       "category": "Rani · Venue · Tegal",
  //       "message": "Sudah, Kak, termasuk venue...",
  //       "time": "09.44",
  //       "unreadCount": 1,
  //       "initial": "TR",
  //       "type": "vendor",
  //       "isUnread": true
  //     }
  //   ]
  // }
  //
  // Sesuaikan nama field dengan response API milikmu.
  // ============================================================

  Future<void> _fetchConversations({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await ApiClient.get('/chat/conversations');
      final rawData = response is List ? response : <dynamic>[];
      final loadedConversations = rawData
          .whereType<Map<String, dynamic>>()
          .map((item) {
        final vendor = item['vendor'] is Map<String, dynamic>
            ? item['vendor'] as Map<String, dynamic>
            : <String, dynamic>{};
        final lastMessage = item['lastMessage'] is Map<String, dynamic>
            ? item['lastMessage'] as Map<String, dynamic>
            : <String, dynamic>{};
        final plan = item['plan'] is Map<String, dynamic>
            ? item['plan'] as Map<String, dynamic>
            : <String, dynamic>{};
        final name = _isVendor
            ? (plan['title'] ?? 'Pelanggan').toString()
            : (vendor['storeName'] ?? 'Vendor').toString();
        final unread = (item['unreadCount'] as num?)?.toInt() ?? 0;
        final rawTime = lastMessage['createdAt'] ?? item['lastMessageAt'];
        final parsedTime = rawTime == null
            ? null
            : DateTime.tryParse(rawTime.toString())?.toLocal();
        final time = parsedTime == null
            ? ''
            : '${parsedTime.hour.toString().padLeft(2, '0')}.'
                '${parsedTime.minute.toString().padLeft(2, '0')}';
        return _ChatConversation(
          id: item['id'].toString(),
          name: name,
          category: _isVendor
              ? (plan['weddingDate']?.toString().split('T').first ?? 'Pelanggan')
              : (vendor['city'] ?? 'Vendor').toString(),
          message: (lastMessage['content'] ??
                  (lastMessage['type'] == 'image' ? 'Mengirim gambar' : 'Belum ada pesan'))
              .toString(),
          time: time,
          initial: _makeInitial(name),
          unreadCount: unread,
          type: 'vendor',
          isUnread: unread > 0,
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _conversations = loadedConversations;
        _errorMessage = null;
      });
    } on ApiException catch (e) {
      if (mounted && !silent) setState(() => _errorMessage = e.message);
    } catch (e) {
      if (mounted && !silent) {
        setState(() => _errorMessage = 'Gagal memuat percakapan.');
      }
    } finally {
      if (mounted && !silent) setState(() => _isLoading = false);
    }
  }

  // ============================================================
  // PENCARIAN DAN FILTER
  // ============================================================

  List<_ChatConversation> get _filteredConversations {
    final keyword = _searchController.text.toLowerCase();

    return _conversations.where((chat) {
      final matchesSearch =
          chat.name.toLowerCase().contains(keyword) ||
          chat.message.toLowerCase().contains(keyword) ||
          chat.category.toLowerCase().contains(keyword);

      bool matchesFilter = true;

      if (_selectedFilter == 'Belum dibaca') {
        matchesFilter = chat.isUnread || chat.unreadCount > 0;
      } else if (_selectedFilter == 'Vendor') {
        matchesFilter = chat.type == 'vendor';
      }

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get _unreadTotal {
    return _conversations.fold(0, (total, chat) => total + chat.unreadCount);
  }

  int get _vendorTotal {
    return _conversations.where((chat) => chat.type == 'vendor').length;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _brown,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // KOMPONEN GLASS
  // ============================================================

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

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Row(
      children: [
        Image.asset(
          'assets/images/logo_header.png',
          width: 125,
          height: 42,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Text(
              'wedding+',
              style: TextStyle(fontFamily: _serif, fontSize: 23, color: _rose),
            );
          },
        ),
        const Spacer(),
        _headerButton(
          Icons.notifications_none,
          () => _showMessage('Belum ada notifikasi'),
          notification: true,
        ),
        const SizedBox(width: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(color: _brown.withValues(alpha: 0.12), blurRadius: 10),
            ],
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: _pink,
                child: Icon(Icons.person, size: 15, color: Colors.white),
              ),
              SizedBox(width: 5),
              Icon(Icons.keyboard_arrow_down, size: 17, color: _textDark),
            ],
          ),
        ),
      ],
    );
  }

  Widget _headerButton(
    IconData icon,
    VoidCallback onTap, {
    bool notification = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: _brown.withValues(alpha: 0.12), blurRadius: 10),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 19, color: _textDark),
            if (notification)
              Positioned(
                top: 7,
                right: 8,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // JUDUL DAN PENCARIAN
  // ============================================================

  Widget _buildTitle() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chat',
          style: TextStyle(fontFamily: _serif, fontSize: 25, color: _textDark),
        ),
        SizedBox(height: 2),
        Text(
          'Semua cerita menuju hari bahagiamu.',
          style: TextStyle(fontSize: 10, color: _hint),
        ),
      ],
    );
  }

  Widget _buildSearch() {
    return _glass(
      radius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.search, size: 18, color: _brown),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(() {});
              },
              style: const TextStyle(fontSize: 10, color: _textDark),
              decoration: const InputDecoration(
                hintText: 'Cari nama atau pesan...',
                hintStyle: TextStyle(fontSize: 9, color: _hint),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                setState(() {
                  _searchController.clear();
                });
              },
              child: const Icon(Icons.close, size: 15, color: _hint),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTER CHAT
  // ============================================================

  Widget _buildFilters() {
    return Row(
      children: _filters.map((filter) {
        final selected = _selectedFilter == filter;

        String label = filter;

        if (filter == 'Belum dibaca') {
          label = 'Belum dibaca · $_unreadTotal';
        } else if (filter == 'Vendor') {
          label = 'Vendor';
        }

        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedFilter = filter;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: selected ? _rose : Colors.white.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? _rose : _pink.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 8,
                  color: selected ? Colors.white : _brown,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // KARTU ASISTEN WEDDING+
  // ============================================================

  Widget _buildAssistantCard() {
    return GestureDetector(
      onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AsistenPage(),
    ),
  );
},
      child: _glass(
        radius: 13,
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Container(
              width: 37,
              height: 37,
              decoration: const BoxDecoration(
                color: Color(0xFFF0D7D2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: _rose, size: 20),
            ),
            const SizedBox(width: 9),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Asisten Wedding+',
                    style: TextStyle(
                      fontFamily: _serif,
                      fontSize: 13,
                      color: _textDark,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Yuk, fokus ke tiga prioritas persiapanmu minggu ini.',
                    style: TextStyle(fontSize: 8, height: 1.4, color: _hint),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Column(
              children: [
                const Text(
                  '09.42',
                  style: TextStyle(fontSize: 7, color: _hint),
                ),
                const SizedBox(height: 8),
                Icon(Icons.chevron_right, color: _rose, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DAFTAR PERCAKAPAN
  // ============================================================

  Widget _buildConversationList() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: CircularProgressIndicator(color: _rose),
        ),
      );
    }

    if (_errorMessage != null) {
      return _glass(
        radius: 14,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: _rose, size: 25),
            const SizedBox(height: 8),
            const Text(
              'Gagal memuat percakapan',
              style: TextStyle(fontSize: 10, color: _textDark),
            ),
            const SizedBox(height: 5),
            TextButton(
              onPressed: _fetchConversations,
              child: const Text(
                'Coba Lagi',
                style: TextStyle(color: _rose, fontSize: 10),
              ),
            ),
          ],
        ),
      );
    }

    final conversations = _filteredConversations;

    if (conversations.isEmpty) {
      return _glass(
        radius: 14,
        padding: const EdgeInsets.all(22),
        child: const Center(
          child: Text(
            'Belum ada percakapan.',
            style: TextStyle(fontSize: 10, color: _hint),
          ),
        ),
      );
    }

    return _glass(
      radius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Column(
        children: conversations.map((chat) {
          return _buildConversationItem(chat);
        }).toList(),
      ),
    );
  }

  Widget _buildConversationItem(_ChatConversation chat) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailChatPage(
              conversationId: chat.id,
            ),
          ),
        );
        if (mounted) _fetchConversations();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: _pink.withValues(alpha: 0.35)),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: _avatarColor(chat.name),
              child: Text(
                chat.initial.isNotEmpty
                    ? chat.initial
                    : _makeInitial(chat.name),
                style: const TextStyle(
                  fontFamily: _serif,
                  fontSize: 13,
                  color: _rose,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: _serif,
                      fontSize: 12,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    chat.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 7, color: _hint),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    chat.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 8,
                      color: chat.isUnread ? _textDark : _hint,
                      fontWeight: chat.isUnread
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat.time,
                  style: const TextStyle(fontSize: 7, color: _brown),
                ),
                const SizedBox(height: 9),
                if (chat.unreadCount > 0)
                  Container(
                    width: 15,
                    height: 15,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: _rose,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      chat.unreadCount > 9 ? '9+' : '${chat.unreadCount}',
                      style: const TextStyle(fontSize: 8, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _avatarColor(String name) {
    final colors = [
      const Color(0xFFF0D8D3),
      const Color(0xFFEEDFD9),
      const Color(0xFFECE8DC),
      const Color(0xFFF2E0DE),
    ];

    return colors[name.length % colors.length];
  }

  String _makeInitial(String name) {
    final words = name.trim().split(' ');

    if (words.isEmpty || words.first.isEmpty) {
      return '?';
    }

    if (words.length == 1) {
      return words.first.substring(0, 1).toUpperCase();
    }

    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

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
            Icon(icon, size: 23, color: selected ? _textDark : _hint),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: selected ? _textDark : _hint,
                decoration: selected ? TextDecoration.underline : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorBottomNav() {
    return VendorBottomNavigation(
      selectedIndex: 3,
      onTap: (index) => navigateVendorTab(context, from: 3, to: index),
    );
  }

  Widget _buildBottomNav() {
    if (_isVendor) return _buildVendorBottomNav();
    return _glass(
      radius: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(
            Icons.home_outlined,
            'Beranda',
            false,
            () => navigateToBottomTab(context, AppRoutes.home),
          ),
          _navItem(
            Icons.calendar_month_outlined,
            'Rencana',
            false,
            () => navigateToBottomTab(context, AppRoutes.rencana),
          ),
          _navItem(
            Icons.chat_bubble_outline,
            'Chat',
            true,
            () => navigateToBottomTab(context, AppRoutes.chat, isCurrent: true),
          ),
          _navItem(
            Icons.person_outline,
            'User',
            false,
            () => navigateToBottomTab(context, AppRoutes.user),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD HALAMAN
  // ============================================================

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
                return const DecoratedBox(
                  decoration: BoxDecoration(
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
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 105),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTitle(),

                        const SizedBox(height: 12),

                        _buildSearch(),

                        const SizedBox(height: 10),

                        _buildFilters(),

                        const SizedBox(height: 12),

                        _buildAssistantCard(),

                        const SizedBox(height: 12),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Percakapan terbaru',
                              style: TextStyle(
                                fontFamily: _serif,
                                fontSize: 14,
                                color: _brown,
                              ),
                            ),
                            Text(
                              '$_vendorTotal vendor',
                              style: const TextStyle(fontSize: 8, color: _hint),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        _buildConversationList(),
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

// ============================================================
// MODEL DATA PERCAKAPAN
// ============================================================

class _ChatConversation {
  final String id;
  final String name;
  final String category;
  final String message;
  final String time;
  final String initial;
  final int unreadCount;
  final String type;
  final bool isUnread;

  const _ChatConversation({
    required this.id,
    required this.name,
    required this.category,
    required this.message,
    required this.time,
    required this.initial,
    required this.unreadCount,
    required this.type,
    required this.isUnread,
  });
}