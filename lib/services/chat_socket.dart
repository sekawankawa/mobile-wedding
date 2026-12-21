import 'package:socket_io_client/socket_io_client.dart' as io;

import 'dart:async';

import 'api_client.dart';
import 'session.dart';

class ChatSocket {
  io.Socket? _socket;

  bool get connected => _socket?.connected ?? false;

  static String get _host =>
      ApiClient.baseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');

  Future<void> connect({
    required void Function(Map<String, dynamic> message) onMessage,
    required void Function(String readerId) onRead,
    required void Function(String userId, bool online) onPresence,
    required void Function(String userId) onTyping,
    void Function()? onReconnect,
    void Function(Map<String, dynamic> update)? onConversationUpdated,
  }) async {
    final token = await Session.getAccessToken();
    if (token == null) return;

    final s = io.io(
      '$_host/chat',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableReconnection()
          .disableAutoConnect()
          .build(),
    );

    s.on('message:new', (d) {
      if (d is Map) onMessage(Map<String, dynamic>.from(d));
    });
    s.on('message:read', (d) {
      if (d is Map) onRead('${d['readerId']}');
    });
    s.on('presence:update', (d) {
      if (d is Map) onPresence('${d['userId']}', d['online'] == true);
    });
    s.on('typing', (d) {
      if (d is Map) onTyping('${d['userId']}');
    });
    // server mengabari inbox (pesan terakhir, badge) walau ruang chat tidak sedang dibuka
    s.on('conversation:updated', (d) {
      if (d is Map) onConversationUpdated?.call(Map<String, dynamic>.from(d));
    });
    s.onReconnect((_) => onReconnect?.call());
    s.on(
      'error',
      (_) {},
    ); // "Unauthorized" → server memutus; REST tetap jalan sebagai cadangan

    _socket = s..connect();
  }

  /// Masuk ke ruang percakapan. Mengembalikan daftar userId yang sedang online.
  Future<List<String>> join(String conversationId) async {
    final s = _socket;
    if (s == null) return [];
    final res = await _emitAck(s, 'conversation:join', conversationId);
    final data = res is Map ? res['data'] : null;
    final online = data is Map ? data['online'] : null;
    return online is List ? online.map((e) => '$e').toList() : [];
  }

  /// true kalau server menerima pesan lewat socket. false → pakai REST.
  Future<bool> send(Map<String, dynamic> body) async {
    final s = _socket;
    if (s == null || !s.connected) return false;
    final res = await _emitAck(s, 'message:send', body);
    return res is Map && res['ok'] == true;
  }

  void markRead(String conversationId) {
    if (connected) _socket!.emit('message:read', conversationId);
  }

  void typing(String conversationId) {
    if (connected) _socket!.emit('typing', conversationId);
  }

  void leave(String conversationId) {
    if (connected) _socket!.emit('conversation:leave', conversationId);
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
  }

  Future<dynamic> _emitAck(io.Socket s, String event, dynamic data) async {
    final completer = Completer<dynamic>();
    s.emitWithAck(
      event,
      data,
      ack: (res) {
        if (!completer.isCompleted) completer.complete(res);
      },
    );
    return completer.future.timeout(
      const Duration(seconds: 8),
      onTimeout: () => null,
    );
  }
}