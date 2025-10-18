import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Color(0xFF011A5A), // Latar biru tua
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header (Placeholder untuk judul atau saldo)
            Container(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Home', // Ganti dengan judul atau informasi lain
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            // Konten Utama (Placeholder untuk daftar transaksi atau input)
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Placeholder untuk ringkasan saldo atau grafik
                    Container(
                      height: 100, // Ubah ukuran sesuai kebutuhan
                      color: Colors.grey[200],
                      child: Center(child: Text('Ringkasan Saldo')),
                    ),
                    SizedBox(height: 16),
                    // Placeholder untuk daftar transaksi
                    Expanded(
                      child: Container(
                        color: Colors.grey[200],
                        child: Center(child: Text('Daftar Transaksi')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Tombol Aksi (Placeholder untuk input pemasukan/pengeluaran)
            SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // Placeholder untuk aksi (misal: buka form input)
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF827BFF),
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Tambah Transaksi',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontFamily: 'Poppins',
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
