// lib/screens/home_page.dart
import 'package:flutter/material.dart';
import 'package:pundi_saku/screens/stats_screen.dart';
import 'package:pundi_saku/screens/transaksi_screen.dart';
import 'package:pundi_saku/screens/scan_screen.dart';
import 'package:pundi_saku/screens/profile_screen.dart';
import 'package:pundi_saku/widgets/bottom_navbar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // List halaman berdasarkan index navbar
  final List<Widget> _pages = [
    const TransaksiScreen(),
    const StatistikScreen(),
    const ScanScreen(),
    const ProfileScreen(),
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