// lib/widgets/period_switch.dart
import 'package:flutter/material.dart';

class PeriodSwitch extends StatelessWidget {
  final bool isDaily;
  final VoidCallback onToggle;

  const PeriodSwitch({
    super.key,
    required this.isDaily,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(
        0xFF011A5A,
      ), // Latar belakang dengan warna yang diminta
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 26.0),
      // Padding atas-bawah untuk ruang
      child: Container(
        // Hilangkan Center, buat full width
        width: double.infinity, // Ukuran full kanan-kiri
        decoration: BoxDecoration(
          color: Colors.white, // Latar keseluruhan pill putih untuk kontras
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max, // Maksimalkan ukuran row
          children: [
            Expanded(
              // Bagian Harian ambil setengah lebar
              child: GestureDetector(
                onTap: () {
                  if (!isDaily) onToggle();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isDaily
                        ? const Color(0xFF827BFF)
                        : Colors.white, // Ungu untuk terpilih
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(50),
                      bottomLeft: Radius.circular(50),
                    ),
                  ),
                  child: Center(
                    // Text di tengah bagiannya
                    child: Text(
                      'Harian',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        color: isDaily ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              // Bagian Bulanan ambil setengah lebar
              child: GestureDetector(
                onTap: () {
                  if (isDaily) onToggle();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: !isDaily ? const Color(0xFF827BFF) : Colors.white,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(50),
                      bottomRight: Radius.circular(50),
                    ),
                  ),
                  child: Center(
                    // Text di tengah bagiannya
                    child: Text(
                      'Bulanan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        color: !isDaily ? Colors.white : Colors.black,
                      ),
                    ),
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
