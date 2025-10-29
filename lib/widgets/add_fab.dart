// lib/widgets/add_fab.dart
import 'package:flutter/material.dart';
import 'package:pundi_saku/screens/create_report_page.dart'; // Import halaman baru untuk membuat laporan

class AddFab extends StatelessWidget {
  const AddFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        // Navigasi ke halaman untuk membuat laporan baru
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreateReportPage()),
        );
      },
      backgroundColor: const Color(0xFF827BFF), // Warna ungu seperti gambar
      shape: const CircleBorder(), // Bentuk lingkaran sempurna
      child: const Icon(
        Icons.add,
        color: Colors.white,
        size: 30,
      ),
    );
  }
}