// lib/widgets/stats_chart_widget.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class StatsChartWidget extends StatelessWidget {
  const StatsChartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Data contoh; ganti dengan data dinamis jika perlu
    final List<Map<String, dynamic>> data = [
      {'percent': 70, 'label': 'Makanan', 'color': const Color(0xFF827BFF), 'amount': 'Rp 105.000'},
      {'percent': 20, 'label': 'Transportasi', 'color': const Color(0xFF011A5A), 'amount': 'Rp 30.000'},
      {'percent': 10, 'label': 'Kesehatan', 'color': const Color(0xFFFFA500), 'amount': 'Rp 15.000'},
    ];

    return Column(
      children: [
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 0,
              centerSpaceRadius: 40,
              sections: data.map((item) => PieChartSectionData(
                value: item['percent'].toDouble(),
                color: item['color'],
                title: '${item['percent']}%',
                radius: 50,
              )).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Label dengan panah (disesuaikan secara manual berdasarkan data)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            const Row(
              children: [
                Icon(Icons.arrow_left, color: Colors.black),
                Text('Makanan'),
              ],
            ),
            const Row(
              children: [
                Text('Transportasi'),
                Icon(Icons.arrow_right, color: Colors.black),
              ],
            ),
          ],
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Kesehatan'),
            Icon(Icons.arrow_right, color: Colors.black),
          ],
        ),
        const SizedBox(height: 16),
        // List penjelasan
        ...data.map((item) => _buildStatsItem(
          '${item['percent']}%',
          item['label'],
          item['amount'],
          item['color'],
        )),
      ],
    );
  }

  Widget _buildStatsItem(String percent, String category, String amount, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Text(percent, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(child: Text(category)),
          Text(amount),
        ],
      ),
    );
  }
}