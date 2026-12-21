import 'package:flutter/material.dart';

import '../home/chat_page.dart';
import 'vendor_booking_page.dart';
import 'vendor_home_page.dart';
import 'vendor_schedule_page.dart';

/// Pindah tab navigasi bawah vendor: 0 Beranda, 1 Booking, 2 Jadwal, 3 Chat.
///
/// Satu fungsi untuk semua halaman supaya perilakunya sama:
/// - Beranda selalu membuka dashboard dan mengosongkan tumpukan halaman.
/// - Tab lain menggantikan tab sebelumnya dan hanya menyisakan Beranda di bawahnya,
///   jadi tombol kembali selalu menuju Beranda dan tumpukan tidak menumpuk.
void navigateVendorTab(
  BuildContext context, {
  required int from,
  required int to,
}) {
  if (from == to) return;
  final nav = Navigator.of(context);

  if (to == 0) {
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const VendorHomePage()),
      (route) => false,
    );
    return;
  }

  final Widget page = switch (to) {
    1 => const VendorBookingPage(),
    2 => const VendorSchedulePage(),
    _ => const ChatPage(),
  };
  nav.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => page),
    (route) => route.isFirst,
  );
}