import 'package:flutter/material.dart';

abstract final class AppRoutes {
  static const home = '/home';
  static const pencarian = '/pencarian';
  static const tabungan = '/tabungan';
  static const chat = '/chat';
  static const user = '/user';
  static const rencana = '/rencana';
  static const statusBooking = '/status-booking';
}

void navigateToBottomTab(
  BuildContext context,
  String routeName, {
  bool isCurrent = false,
}) {
  if (isCurrent || ModalRoute.of(context)?.settings.name == routeName) {
    return;
  }

  Navigator.of(context).pushNamedAndRemoveUntil(
    routeName,
    (route) => false,
  );
}

/// Bubble chat mengambang di atas tombol User (kanan bawah),
/// siap dipasang di Stack halaman user.
class FloatingChatBubble extends StatelessWidget {
  const FloatingChatBubble({
    super.key,
    this.bottomOffset = 92,
    this.rightOffset = 22,
    this.onTap,
  });

  final double bottomOffset;
  final double rightOffset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: rightOffset,
      bottom: bottomOffset,
      child: SafeArea(
        top: false,
        left: false,
        child: Material(
          color: Colors.transparent,
          elevation: 6,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap ??
                () {
                  if (ModalRoute.of(context)?.settings.name == AppRoutes.chat) {
                    return;
                  }
                  Navigator.of(context).pushNamed(AppRoutes.chat);
                },
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFC58A85),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.chat_bubble_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}