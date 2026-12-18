import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:pundi_saku/models/transaction_record.dart';
import 'package:pundi_saku/repositories/transaction_repository.dart';
import 'package:pundi_saku/widgets/stats_chart_widget.dart';
import 'package:pundi_saku/widgets/stats_month_selector.dart';
import 'package:pundi_saku/widgets/stats_row.dart';
import 'package:pundi_saku/widgets/type_switch.dart';

class StatistikScreen extends StatefulWidget {
  const StatistikScreen({super.key});

  @override
  State<StatistikScreen> createState() => _StatistikScreenState();
}

class _StatistikScreenState extends State<StatistikScreen> {
  final _repository = TransactionRepository();
  DateTime _currentDate = DateTime.now();
  bool _isPendapatan = false;
  String _selectedPeriod = 'Bulanan';
  bool _loading = true;
  String? _error;
  List<TransactionRecord> _transactions = const [];

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    _loadStatistics();
  }

  DateTime get _periodStart {
    if (_selectedPeriod == 'Tahunan') return DateTime(_currentDate.year, 1, 1);
    if (_selectedPeriod == 'Mingguan') {
      final dayOffset = _currentDate.weekday - DateTime.monday;
      final date = DateTime(
        _currentDate.year,
        _currentDate.month,
        _currentDate.day,
      );
      return date.subtract(Duration(days: dayOffset));
    }
    return DateTime(_currentDate.year, _currentDate.month, 1);
  }

  DateTime get _periodEnd {
    if (_selectedPeriod == 'Tahunan')
      return DateTime(_currentDate.year + 1, 1, 1);
    if (_selectedPeriod == 'Mingguan')
      return _periodStart.add(const Duration(days: 7));
    return DateTime(_currentDate.year, _currentDate.month + 1, 1);
  }

  String get _periodLabel {
    if (_selectedPeriod == 'Tahunan') return '${_currentDate.year}';
    if (_selectedPeriod == 'Mingguan') {
      return '${DateFormat('dd MMM', 'id_ID').format(_periodStart)} - ${DateFormat('dd MMM yyyy', 'id_ID').format(_periodEnd.subtract(const Duration(days: 1)))}';
    }
    return DateFormat('MMMM yyyy', 'id_ID').format(_currentDate);
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final transactions = await _repository.listTransactions(
        start: _periodStart,
        end: _periodEnd,
      );
      if (!mounted) return;
      setState(() {
        _transactions = transactions;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Statistik gagal dimuat: $error';
      });
    }
  }

  void _movePeriod(int offset) {
    if (_selectedPeriod == 'Tahunan') {
      _currentDate = DateTime(
        _currentDate.year + offset,
        _currentDate.month,
        1,
      );
    } else if (_selectedPeriod == 'Mingguan') {
      _currentDate = _currentDate.add(Duration(days: offset * 7));
    } else {
      _currentDate = DateTime(
        _currentDate.year,
        _currentDate.month + offset,
        1,
      );
    }
    setState(() {});
    _loadStatistics();
  }

  void _changePeriod(String period) {
    setState(() => _selectedPeriod = period);
    _loadStatistics();
  }

  @override
  Widget build(BuildContext context) {
    final income = _transactions
        .where((item) => item.isIncome)
        .fold<double>(0, (sum, item) => sum + item.amount);
    final expense = _transactions
        .where((item) => !item.isIncome)
        .fold<double>(0, (sum, item) => sum + item.amount);
    final selected = _transactions
        .where((item) => item.isIncome == _isPendapatan)
        .toList();
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          StatsMonthSelector(
            monthYear: _periodLabel,
            onPrevious: () => _movePeriod(-1),
            onNext: () => _movePeriod(1),
            selectedPeriod: _selectedPeriod,
            onPeriodChanged: _changePeriod,
          ),
          TypeSwitch(
            isPendapatan: _isPendapatan,
            onToggle: () => setState(() => _isPendapatan = !_isPendapatan),
          ),
          StatsRow(income: income, expense: expense, total: income - expense),
          Expanded(child: _buildContent(selected)),
        ],
      ),
    );
  }

  Widget _buildContent(List<TransactionRecord> selected) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null)
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _loadStatistics,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    return RefreshIndicator(
      onRefresh: _loadStatistics,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
        children: [
          StatsChartWidget(transactions: selected),
          if (selected.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Center(
                child: Text(
                  'Belum ada data pada periode ini',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
