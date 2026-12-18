import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:pundi_saku/models/transaction_record.dart';
import 'package:pundi_saku/repositories/transaction_repository.dart';
import 'package:pundi_saku/screens/create_report_page.dart';

class TransaksiScreen extends StatefulWidget {
  const TransaksiScreen({super.key});

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  final _repository = TransactionRepository();
  DateTime _currentDate = DateTime.now();
  bool _isDaily = true;
  bool _loading = true;
  String? _error;
  List<TransactionRecord> _transactions = const [];

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    _loadTransactions();
  }

  DateTime get _start => DateTime(_currentDate.year, _currentDate.month, 1);
  DateTime get _end => DateTime(_currentDate.year, _currentDate.month + 1, 1);

  Future<void> _loadTransactions() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final transactions = await _repository.listTransactions(
        start: _start,
        end: _end,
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
        _error = 'Transaksi gagal dimuat: $error';
      });
    }
  }

  void _moveMonth(int offset) {
    setState(
      () => _currentDate = DateTime(
        _currentDate.year,
        _currentDate.month + offset,
        1,
      ),
    );
    _loadTransactions();
  }

  Future<void> _openForm([TransactionRecord? transaction]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateReportPage(transaction: transaction),
      ),
    );
    if (changed == true) _loadTransactions();
  }

  Future<void> _delete(TransactionRecord transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text('Data transaksi ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _repository.deleteTransaction(transaction.id);
      _loadTransactions();
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menghapus: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final income = _transactions
        .where((item) => item.isIncome)
        .fold<double>(0, (sum, item) => sum + item.amount);
    final expense = _transactions
        .where((item) => !item.isIncome)
        .fold<double>(0, (sum, item) => sum + item.amount);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF011A5A),
        foregroundColor: Colors.white,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _moveMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(DateFormat('MMMM yyyy', 'id_ID').format(_currentDate)),
            IconButton(
              onPressed: () => _moveMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: const Color(0xFF827BFF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF011A5A),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Harian')),
                ButtonSegment(value: false, label: Text('Bulanan')),
              ],
              selected: {_isDaily},
              onSelectionChanged: (value) =>
                  setState(() => _isDaily = value.first),
            ),
          ),
          Container(
            color: const Color(0xFF011A5A),
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _summary('Pendapatan', income, Colors.green),
                _summary('Pengeluaran', expense, Colors.red),
                _summary('Saldo', income - expense, Colors.white),
              ],
            ),
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _summary(String label, double value, Color color) => Column(
    children: [
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      Text(
        NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        ).format(value),
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    ],
  );

  Widget _buildContent() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return _errorState();
    if (_transactions.isEmpty)
      return const Center(
        child: Text(
          'Belum ada transaksi pada periode ini',
          style: TextStyle(color: Colors.grey),
        ),
      );
    if (!_isDaily) return _buildMonthlySummary();
    return RefreshIndicator(
      onRefresh: _loadTransactions,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
        itemCount: _transactions.length,
        itemBuilder: (context, index) => _transactionTile(_transactions[index]),
      ),
    );
  }

  Widget _buildMonthlySummary() {
    final grouped = <String, double>{};
    final types = <String, TransactionType>{};
    for (final transaction in _transactions) {
      final key =
          '${transaction.type.name}:${transaction.categoryName ?? 'Tanpa kategori'}';
      grouped[key] = (grouped[key] ?? 0) + transaction.amount;
      types[key] = transaction.type;
    }
    final entries = grouped.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final type = types[entry.key]!;
        final label = entry.key.substring(entry.key.indexOf(':') + 1);
        final color = type == TransactionType.income
            ? Colors.green
            : Colors.red;
        return Card(
          child: ListTile(
            leading: Icon(
              type == TransactionType.income
                  ? Icons.arrow_downward
                  : Icons.arrow_upward,
              color: color,
            ),
            title: Text(label),
            subtitle: Text(
              type == TransactionType.income
                  ? 'Pendapatan bulan ini'
                  : 'Pengeluaran bulan ini',
            ),
            trailing: Text(
              NumberFormat.currency(
                locale: 'id_ID',
                symbol: 'Rp ',
                decimalDigits: 0,
              ).format(entry.value),
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  Widget _errorState() => Center(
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
            onPressed: _loadTransactions,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    ),
  );

  Widget _transactionTile(TransactionRecord transaction) {
    final color = transaction.isIncome ? Colors.green : Colors.red;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(.12),
          child: Icon(
            transaction.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
          ),
        ),
        title: Text(
          transaction.categoryName ??
              (transaction.isIncome ? 'Pendapatan' : 'Pengeluaran'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${DateFormat('dd MMM yyyy', 'id_ID').format(transaction.transactionDate)}${transaction.description == null ? '' : '\n${transaction.description}'}',
        ),
        isThreeLine: transaction.description != null,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') _openForm(transaction);
            if (value == 'delete') _delete(transaction);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Ubah')),
            PopupMenuItem(value: 'delete', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }
}
