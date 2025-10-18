import 'package:flutter/material.dart';
import 'package:pundi_saku/screens/auth_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  _LandingPageState createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      'image': 'assets/images/bg1.jpg',
      'title': 'Selamat Datang di PundiSaku',
      'description':
          'Kelola keuanganmu dengan cara yang lebih mudah dan praktis.',
    },
    {
      'image': 'assets/images/bg2.jpg',
      'title': 'Catat, Kendalikan, dan Rencanakan',
      'description': 'Pantau pengeluaran dan pemasukanmu dalam satu tempat.',
    },
    {
      'image': 'assets/images/bg3.png',
      'title': 'Siap Finansial Sejak Hari Ini',
      'description':
          'Yuk mulai perjalanan finansial sehatmu bersama PundiSaku!',
    },
  ];

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Halaman atas: Latar putih dengan gambar sesuai aslinya
            Expanded(
              flex: 1, // Mengurangi proporsi halaman atas
              child: Container(
                color: Colors.white,
                child: Center(
                  child: Image.asset(
                    _pages[_currentPage]['image']!,
                    fit: BoxFit
                        .contain, // Menggunakan fit contain agar sesuai aslinya
                    width:
                        MediaQuery.of(context).size.width *
                        1, // Lebar 80% dari layar
                    height: double.infinity,
                  ),
                ),
              ),
            ),
            // Halaman bawah: Teks, indikator, dan tombol dengan radius dan margin
            Expanded(
              flex: 1, // Meningkatkan proporsi halaman bawah agar "naik"
              child: Container(
                decoration: BoxDecoration(
                  color: Color(0xFF011A5A),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(50),
                    topRight: Radius.circular(50),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    30.0,
                    16.0,
                    30.0,
                    20.0,
                  ), // Margin kanan kiri 30, bawah 20
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _pages[_currentPage]['title']!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            SizedBox(height: 16),
                            Text(
                              _pages[_currentPage]['description']!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_pages.length, (i) {
                          return Container(
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentPage == i
                                  ? Colors.white
                                  : Colors.white30,
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: 32),
                      SizedBox(
                        width:
                            double.infinity, // Lebar tombol full dalam padding
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              if (_currentPage < _pages.length - 1) {
                                _currentPage++;
                              } else {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AuthPage(),
                                  ),
                                );
                              }
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _currentPage == 2
                                ? Color(0xFF827BFF)
                                : Colors.white,
                            foregroundColor: _currentPage == 2
                                ? Colors.white
                                : Color(0xFF011A5A),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            _currentPage == 2 ? 'Mulai' : 'Lanjut',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 70),
                    ],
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
