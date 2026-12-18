import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pundi_saku/models/transaction_record.dart';

class StatsChartWidget extends StatelessWidget {
  final List<TransactionRecord> transactions;

  const StatsChartWidget({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final grouped = <String, double>{};
    for (final transaction in transactions) {
      final category = transaction.categoryName ?? 'Tanpa kategori';
      grouped[category] = (grouped[category] ?? 0) + transaction.amount;
    }
    final total = grouped.values.fold<double>(0, (sum, amount) => sum + amount);
    final entries = grouped.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) return const SizedBox.shrink();
    final colors = [
      const Color(0xFF827BFF),
      const Color(0xFF011A5A),
      const Color(0xFFFFA500),
      const Color(0xFF4CAF50),
      const Color(0xFFE57373),
      const Color(0xFF26A69A),
    ];
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 42,
              sections: [
                for (var index = 0; index < entries.length; index++)
                  PieChartSectionData(
                    value: entries[index].value,
                    color: colors[index % colors.length],
                    title: '${(entries[index].value / total * 100).round()}%',
                    radius: 62,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < entries.length; index++)
          _buildStatsItem(entries[index], total, colors[index % colors.length]),
      ],
    );
  }

  Widget _buildStatsItem(
    MapEntry<String, double> entry,
    double total,
    Color color,
  ) {
    final percent = entry.value / total * 100;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 42,
            child: Text(
              '${percent.round()}%',
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(entry.key)),
          Text(
            NumberFormat.currency(
              locale: 'id_ID',
              symbol: 'Rp ',
              decimalDigits: 0,
            ).format(entry.value),
          ),
        ],
      ),
    );
  }
}
