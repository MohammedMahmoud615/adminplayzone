import 'package:adminplayzone/features/blocked_periods/presentation/widgets/helpers/blocked_period_time_helper.dart';
import 'package:flutter/material.dart';


class BlockedPeriodTimeSelector extends StatefulWidget {
  const BlockedPeriodTimeSelector({
    super.key,
    required this.field,
    required this.dates,
    required this.bookedSlots,
    required this.onChanged,
  });

  final Map<String, dynamic> field;
  final List<DateTime> dates;
  final Map<String, List<Map<String, dynamic>>> bookedSlots;

  final void Function(int start, int end) onChanged;

  @override
  State<BlockedPeriodTimeSelector> createState() =>
      _BlockedPeriodTimeSelectorState();
}

class _BlockedPeriodTimeSelectorState
    extends State<BlockedPeriodTimeSelector> {
  int? _start;
  int? _end;

  late final List<int> _slots;

  @override
  void initState() {
    super.initState();
    _slots = BlockedPeriodTimeHelper.buildHourlySlots(widget.field);
  }

  bool _occupied(int start) {
    return BlockedPeriodTimeHelper.isOccupied(
      start: start,
      end: start + 60,
      dates: widget.dates,
      bookedSlots: widget.bookedSlots,
    );
  }

  void _select(int start) {
    if (_occupied(start)) return;

    if (_start == null || start < _start!) {
      setState(() {
        _start = start;
        _end = start + 60;
      });

      widget.onChanged(_start!, _end!);
      return;
    }

    final newEnd = start + 60;

    final available = BlockedPeriodTimeHelper.isRangeAvailable(
      start: _start!,
      end: newEnd,
      slots: _slots,
      dates: widget.dates,
      bookedSlots: widget.bookedSlots,
    );

    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('توجد ساعة مشغولة داخل هذه الفترة.'),
        ),
      );
      return;
    }

    setState(() => _end = newEnd);
    widget.onChanged(_start!, _end!);
  }

  @override
  Widget build(BuildContext context) {
    if (_slots.isEmpty) {
      return const Text('لا توجد ساعات عمل صالحة لهذا الملعب.');
    }

    if (widget.dates.isEmpty) {
      return const Text('لا توجد أيام عمل ضمن الاختيارات.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _legend(Colors.green, 'متاح'),
            _legend(Colors.red, 'مشغول'),
            _legend(Colors.blue, 'محدد'),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _slots.map((start) {
            final occupied = _occupied(start);

            final selected = _start != null &&
                _end != null &&
                start >= _start! &&
                start + 60 <= _end!;

            final color = occupied
                ? Colors.red
                : selected
                    ? Colors.blue
                    : Colors.green;

            return InkWell(
              onTap: occupied ? null : () => _select(start),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  border: Border.all(color: color),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      '${BlockedPeriodTimeHelper.formatHour(start)}'
                      ' - '
                      '${BlockedPeriodTimeHelper.formatHour(start + 60)}',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      occupied
                          ? 'مشغول'
                          : selected
                              ? 'محدد'
                              : 'متاح',
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        if (_start != null && _end != null) ...[
          const SizedBox(height: 12),
          Text(
            'الفترة المختارة: '
            '${BlockedPeriodTimeHelper.formatHour(_start!)}'
            ' - '
            '${BlockedPeriodTimeHelper.formatHour(_end!)}'
            '\nالمدة: ${(_end! - _start!) ~/ 60} ساعة',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _start = null;
                _end = null;
              });
              widget.onChanged(0, 0);
            },
            icon: const Icon(Icons.clear),
            label: const Text('إلغاء اختيار الوقت'),
          ),
        ],
      ],
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label),
      ],
    );
  }
}