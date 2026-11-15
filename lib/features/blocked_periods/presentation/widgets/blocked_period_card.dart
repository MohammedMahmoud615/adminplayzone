
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BlockedPeriodCard extends StatelessWidget {
  const BlockedPeriodCard({
    super.key,
    required this.fieldName,
    required this.start,
    required this.end,
    required this.reason,
    required this.onDelete,
  });

  final String fieldName;
  final DateTime start;
  final DateTime end;
  final String reason;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final dateFormat = DateFormat('yyyy/MM/dd', 'ar');
    final timeFormat = DateFormat('hh:mm a', 'ar');

    final sameDate =
        start.year == end.year &&
        start.month == end.month &&
        start.day == end.day;

    final details = reason.trim().isEmpty
        ? 'لا توجد تفاصيل'
        : reason.trim();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: theme.dividerColor.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // معلومات الملعب والتفاصيل
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.event_busy_rounded,
                    color: Colors.orange,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fieldName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        'التفاصيل: $details',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  onPressed: onDelete,
                  tooltip: 'حذف التجميد',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),

            const Divider(height: 28),

            // تاريخ البداية
            _InfoRow(
              icon: Icons.calendar_month_rounded,
              label: 'بداية التجميد',
              value: dateFormat.format(start),
            ),

            const SizedBox(height: 12),

            // تاريخ النهاية
            _InfoRow(
              icon: Icons.event_available_rounded,
              label: 'نهاية التجميد',
              value: dateFormat.format(end),
            ),

            const SizedBox(height: 12),

            // الوقت
            _InfoRow(
              icon: Icons.schedule_rounded,
              label: 'الوقت',
              value:
                  '${timeFormat.format(start)} - ${timeFormat.format(end)}',
            ),

            const SizedBox(height: 12),

            // نوع الفترة
            Row(
              children: [
                Icon(
                  sameDate
                      ? Icons.event_rounded
                      : Icons.date_range_rounded,
                  size: 18,
                  color: Colors.orange,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    sameDate
                        ? 'تجميد في يوم واحد'
                        : 'فترة متعددة الأيام',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // حالة التجميد
            Row(
              children: [
                const Icon(
                  Icons.lock_clock_rounded,
                  size: 18,
                  color: Colors.orange,
                ),

                const SizedBox(width: 8),

                Text(
                  'غير متاح للحجز',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: theme.colorScheme.primary,
        ),

        const SizedBox(width: 8),

        Text(
          '$label: ',
          style: theme.textTheme.bodyMedium,
        ),

        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
