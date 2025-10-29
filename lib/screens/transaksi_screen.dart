// lib/features/transaksi/presentation/transaksi_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:pundi_saku/widgets/month_selector.dart';
import 'package:pundi_saku/widgets/period_switch.dart';
import 'package:pundi_saku/widgets/stats_row.dart';

class TransaksiScreen extends StatefulWidget {
  const TransaksiScreen({super.key});

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  late DateTime _currentDate;
  bool _isDaily = true; // Default ke Harian

  @override
  void initState() {
    super.initState();
    _currentDate = DateTime.now();
    initializeDateFormatting('id_ID', null).then((_) {
      setState(() {}); // Refresh jika diperlukan setelah inisialisasi
    });
  }

  void _previousMonth() {
    setState(() {
      _currentDate = DateTime(_currentDate.year, _currentDate.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentDate = DateTime(_currentDate.year, _currentDate.month + 1, 1);
    });
  }

  String get _currentMonthYear {
    return DateFormat('MMMM yyyy', 'id_ID').format(_currentDate);
  }

  void _togglePeriod() {
    setState(() {
      _isDaily = !_isDaily;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(
        255,
        255,
        255,
        255,
      ), // Latar biru primary color
      body: Column(
        children: [
          // Widget 1: Topbar pemilih bulan
          MonthSelector(
            monthYear: _currentMonthYear,
            onPrevious: _previousMonth,
            onNext: _nextMonth,
          ),
          // Widget 2: Switch Harian/Bulanan
          PeriodSwitch(isDaily: _isDaily, onToggle: _togglePeriod),
          // Widget 3: Row stats
          StatsRow(income: 0.00, expense: 0.00, total: 0.00),
          // Area kosong di tengah (bisa diganti dengan ListView transaksi nanti)
          const Expanded(
            child: Center(
              child: Text(
                'Belum ada transaksi', // Placeholder
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
