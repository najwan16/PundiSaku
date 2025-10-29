// lib/screens/create_report_page.dart (Placeholder untuk halaman membuat laporan baru)
import 'package:flutter/material.dart';

class CreateReportPage extends StatelessWidget {
  const CreateReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Laporan Baru'),
        backgroundColor: const Color(0xFF011A5A),
      ),
      body: const Center(
        child: Text(
          'Ini adalah halaman untuk membuat laporan baru',
          style: TextStyle(fontSize: 24, fontFamily: 'Poppins'),
        ),
      ),
    );
  }
}