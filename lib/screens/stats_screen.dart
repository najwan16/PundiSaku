// lib/features/statistik/presentation/statistik_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart'; // Import fl_chart untuk pie chart
import 'package:pundi_saku/widgets/stats_month_selector.dart';
import 'package:pundi_saku/widgets/type_switch.dart';
import 'package:pundi_saku/widgets/stats_chart_widget.dart';

class StatistikScreen extends StatefulWidget {
  const StatistikScreen({super.key});

  @override
  State<StatistikScreen> createState() => _StatistikScreenState();
}

class _StatistikScreenState extends State<StatistikScreen> {
  late DateTime _currentDate;
  bool _isPendapatan = true; // Default ke Pendapatan
  String _selectedPeriod = 'Bulanan'; // Default periode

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

  void _toggleType() {
    setState(() {
      _isPendapatan = !_isPendapatan;
    });
  }

  void _changePeriod(String newPeriod) {
    setState(() {
      _selectedPeriod = newPeriod;
      // Logika tambahan jika perlu, misalnya update data berdasarkan periode
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Widget 1: Topbar pemilih bulan dengan dropdown periode
          StatsMonthSelector(
            monthYear: _currentMonthYear,
            onPrevious: _previousMonth,
            onNext: _nextMonth,
            selectedPeriod: _selectedPeriod,
            onPeriodChanged: _changePeriod,
          ),
          // Widget 2: Switch Pendapatan/Pengeluaran
          TypeSwitch(
            isPendapatan: _isPendapatan,
            onToggle: _toggleType,
          ),
          // Widget 3: Pie Chart dan label beserta list penjelasan
          const StatsChartWidget(),
        ],
      ),
    );
  }
}