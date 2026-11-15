import 'package:adminplayzone/features/bookings/presentation/widgets/booking_day_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BookingDateSelector extends StatelessWidget {
  final DateTime selectedDate;
  final List<DateTime> weekDays;
  final ValueChanged<DateTime> onDateSelected;

  const BookingDateSelector({
    super.key,
    required this.selectedDate,
    required this.weekDays,
    required this.onDateSelected,
  });

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                color: colors.primary,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'اختر يوم الحجوزات',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                DateFormat('yyyy/MM/dd', 'ar').format(selectedDate),
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              itemCount: weekDays.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final date = weekDays[index];
          
                return BookingDayItem(
                  date: date,
                  isSelected: _isSameDay(date, selectedDate),
                  onTap: () => onDateSelected(date),
                );
              },
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}