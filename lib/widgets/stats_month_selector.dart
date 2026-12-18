// lib/widgets/stats_month_selector.dart
import 'package:flutter/material.dart';

class StatsMonthSelector extends StatefulWidget {
  final String monthYear;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String selectedPeriod;
  final ValueChanged<String> onPeriodChanged;

  const StatsMonthSelector({
    super.key,
    required this.monthYear,
    required this.onPrevious,
    required this.onNext,
    required this.selectedPeriod,
    required this.onPeriodChanged,
  });

  @override
  State<StatsMonthSelector> createState() => _StatsMonthSelectorState();
}

class _StatsMonthSelectorState extends State<StatsMonthSelector> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF011A5A), // Navy background
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_left,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: widget.onPrevious,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              Text(
                widget.monthYear,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(
                  Icons.arrow_right,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: widget.onNext,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          DropdownButton<String>(
            value: widget.selectedPeriod,
            icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
            underline: const SizedBox(), // Hilangkan garis bawah
            dropdownColor: const Color(0xFF011A5A), // Background dropdown
            style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
            items: <String>['Mingguan', 'Bulanan', 'Tahunan'].map((
              String value,
            ) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                widget.onPeriodChanged(newValue);
              }
            },
          ),
        ],
      ),
    );
  }
}
