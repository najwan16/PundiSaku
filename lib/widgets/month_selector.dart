// lib/features/transaksi/presentation/widgets/month_selector.dart
import 'package:flutter/material.dart';

class MonthSelector extends StatelessWidget {
  final String monthYear;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const MonthSelector({
    super.key,
    required this.monthYear,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF011A5A), // Navy background
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment
            .center, // Ubah ke center agar grup tombol dan teks berada di tengah
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_left, color: Colors.white, size: 30),
            onPressed: onPrevious,
            padding: EdgeInsets
                .zero, // Hilangkan padding default IconButton agar lebih dekat
            constraints:
                const BoxConstraints(), // Hilangkan constraints default untuk fleksibilitas
          ),
          const SizedBox(
            width: 4,
          ), // Jarak kecil antara tombol kiri dan teks (sesuaikan jika perlu)
          Text(
            monthYear,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(
            width: 4,
          ), // Jarak kecil antara teks dan tombol kanan (sesuaikan jika perlu)
          IconButton(
            icon: const Icon(Icons.arrow_right, color: Colors.white, size: 30),
            onPressed: onNext,
            padding: EdgeInsets
                .zero, // Hilangkan padding default IconButton agar lebih dekat
            constraints:
                const BoxConstraints(), // Hilangkan constraints default untuk fleksibilitas
          ),
        ],
      ),
    );
  }
}
