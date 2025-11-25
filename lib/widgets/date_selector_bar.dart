import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateSelectorBar extends StatefulWidget {
  final Function(DateTime) onDateSelected;
  final DateTime selectedDate;

  const DateSelectorBar({
    super.key,
    required this.onDateSelected,
    required this.selectedDate,
  });

  @override
  State<DateSelectorBar> createState() => _DateSelectorBarState();
}

class _DateSelectorBarState extends State<DateSelectorBar> {
  List<DateTime> get dateRange {
    final today = DateTime.now();
    return List.generate(5, (index) => today.subtract(Duration(days: 2 - index)));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: dateRange.length,
        itemBuilder: (context, index) {
          final date = dateRange[index];
          final isToday = DateTime.now().day == date.day &&
              DateTime.now().month == date.month &&
              DateTime.now().year == date.year;
          final isSelected = widget.selectedDate.day == date.day &&
              widget.selectedDate.month == date.month &&
              widget.selectedDate.year == date.year;

          return GestureDetector(
            onTap: () {
              widget.onDateSelected(date);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.grey[200],
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat.E().format(date).toUpperCase(), // TUE
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isToday ? 'TODAY' : '${date.day}',
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black54,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
