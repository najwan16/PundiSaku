import 'package:flutter/material.dart';
import 'package:pundi_saku/screens/auth_page.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  _LandingScreenState createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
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
    final size = MediaQuery.of(context).size;
    final double scaleH = size.height / 800.0;
    final double scaleW = size.width / 360.0;
    final double scale = (scaleH < scaleW ? scaleH : scaleW).clamp(0.5, 1.0);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Halaman atas: Latar putih dengan gambar sesuai aslinya
            Expanded(
              flex: 1,
              child: Container(
                color: Colors.white,
                child: Center(
                  child: Image.asset(
                    _pages[_currentPage]['image']!,
                    fit: BoxFit.contain,
                    width: size.width * 1,
                    height: double.infinity,
                  ),
                ),
              ),
            ),
            // Halaman bawah: Teks, indikator, dan tombol dengan radius dan margin
            Expanded(
              flex: 1,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF011A5A),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(50),
                    topRight: Radius.circular(50),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    30.0,
                    16.0 * scale,
                    30.0,
                    20.0 * scale,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _pages[_currentPage]['title']!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 36 * scale,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            SizedBox(height: 16 * scale),
                            Text(
                              _pages[_currentPage]['description']!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16 * scale,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 32 * scale),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_pages.length, (i) {
                          return Container(
                            margin: EdgeInsets.symmetric(horizontal: 4 * scale),
                            width: 8 * scale,
                            height: 8 * scale,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentPage == i
                                  ? Colors.white
                                  : Colors.white30,
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: 32 * scale),
                      SizedBox(
                        width: double.infinity,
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
                                ? const Color(0xFF827BFF)
                                : Colors.white,
                            foregroundColor: _currentPage == 2
                                ? Colors.white
                                : const Color(0xFF011A5A),
                            padding: EdgeInsets.symmetric(vertical: 12 * scale),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            _currentPage == 2 ? 'Mulai' : 'Lanjut',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16 * scale,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 70 * scale),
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
