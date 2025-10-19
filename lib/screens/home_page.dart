// lib/screens/home_page.dart
import 'package:flutter/material.dart';
import 'package:pundi_saku/screens/stats_page.dart';
import 'package:pundi_saku/screens/transaksi_page.dart';
import 'package:pundi_saku/screens/scan_page.dart';
import 'package:pundi_saku/screens/profile_page.dart';
import 'package:pundi_saku/widgets/bottom_navbar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  // List halaman berdasarkan index navbar
  final List<Widget> _pages = [
    const TransaksiPage(),
    const StatistikPage(),
    const ScanPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}