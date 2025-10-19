// lib/widgets/bottom_nav_bar.dart
import 'package:flutter/material.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.transparent,
      elevation: 0,
      child: Container(
        height: 60.0, // Atur height tetap untuk menghindari overflow
        decoration: BoxDecoration(
          color: const Color(0xFF011A5A),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.cached, 'Transaksi'),
            _buildNavItem(1, Icons.bar_chart, 'Statistik'),
            _buildNavItem(2, Icons.qr_code_scanner, 'Scan'),
            _buildNavItem(3, Icons.person, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = widget.currentIndex == index;
    return GestureDetector(
      onTap: () => widget.onTap(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 4.0,
          horizontal: 12.0,
        ), // Kurangi padding untuk menghemat ruang
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFF827BFF)
                  : Colors.white.withOpacity(0.7),
              size: 22, // Kurangi ukuran icon jika perlu
            ),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFF827BFF)
                    : Colors.white.withOpacity(0.7),
                fontSize: 12, // Kurangi font size untuk menghindari overflow
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
