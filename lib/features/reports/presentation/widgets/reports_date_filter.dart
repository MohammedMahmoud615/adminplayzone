
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportsDateFilter extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;
  final ValueChanged<DateTime> onStartDateChanged;
  final ValueChanged<DateTime> onEndDateChanged;
  final VoidCallback onApply;

  const ReportsDateFilter({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onApply,
  });

  Future<void> _selectDate(
    BuildContext context, {
    required DateTime initialDate,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final result = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (result != null) onSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final format = DateFormat('yyyy/MM/dd');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectDate(
                      context,
                      initialDate: startDate,
                      onSelected: onStartDateChanged,
                    ),
                    icon: const Icon(Icons.calendar_month),
                    label: Text(format.format(startDate)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectDate(
                      context,
                      initialDate: endDate,
                      onSelected: onEndDateChanged,
                    ),
                    icon: const Icon(Icons.event),
                    label: Text(format.format(endDate)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onApply,
                icon: const Icon(Icons.filter_alt_outlined),
                label: const Text('تطبيق الفترة'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
