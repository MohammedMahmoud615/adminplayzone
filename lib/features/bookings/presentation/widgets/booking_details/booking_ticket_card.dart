
import 'package:flutter/material.dart';
import 'booking_details_common.dart';

class BookingTicketCard extends StatelessWidget {
  const BookingTicketCard({
    super.key,
    required this.bookingCode,
    required this.hideBookingCode,
    required this.statusIcon,
    required this.statusColor,
    required this.statusMessage,
  });

  final String bookingCode;
  final bool hideBookingCode;
  final IconData statusIcon;
  final Color statusColor;
  final String statusMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                BookingDetailsIconBox(
                  icon: Icons.confirmation_number_rounded,
                  color: colors.primary,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'رمز الحجز',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 7),
                      SelectableText(
                        hideBookingCode ? 'غير متاح' : bookingCode,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: hideBookingCode
                              ? colors.onSurfaceVariant
                              : colors.primary,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: colors.outlineVariant),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(statusIcon, color: statusColor, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    statusMessage,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
