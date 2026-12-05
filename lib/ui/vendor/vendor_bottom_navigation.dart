
import 'package:flutter/material.dart';

class VendorBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const VendorBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const Color _rose = Color(0xFFC58A85);
  static const Color _dark = Color(0xFF3D3533);
  static const Color _hint = Color(0xFF9A8985);
  static const Color _background = Color(0xFFFFEFEC);

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_outlined, 'Beranda'),
      (Icons.calendar_month_outlined, 'Booking'),
      (Icons.event_available_outlined, 'Jadwal'),
      (Icons.chat_bubble_outline, 'Chat'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 5, 14, 12),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: _rose.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final bool selected = selectedIndex == index;

          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                if (selectedIndex != index) {
                  onTap(index);
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      items[index].$1,
                      size: 23,
                      color: selected ? _dark : _hint,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      items[index].$2,
                      style: TextStyle(
                        fontSize: 10,
                        color: selected ? _dark : _hint,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                    if (selected)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        height: 2,
                        width: 25,
                        decoration: BoxDecoration(
                          color: _dark,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
