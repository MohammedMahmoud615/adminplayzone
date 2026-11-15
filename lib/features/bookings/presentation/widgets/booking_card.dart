import 'package:adminplayzone/core/utils/slot_generator.dart';
import 'package:adminplayzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:adminplayzone/features/bookings/presentation/pages/booking_details_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:simple_animations/simple_animations.dart';

class BookingCard extends StatelessWidget {
  final BookingEntity booking;

  const BookingCard({super.key, required this.booking});

  String get _normalizedStatus => booking.status.trim().toLowerCase();

  Color _getStatusColor(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    switch (_normalizedStatus) {
      case 'completed':
        return colors.primary;

      case 'no_show':
      case 'منتهي':
        return Colors.blueGrey;
      case 'confirmed':
      case 'مجاني':
        return Colors.blue;

      case 'pending':
      case 'انتظار الحجز':
        return Colors.orange;

      default:
        return colors.onSurfaceVariant;
    }
  }

  String _getStatusText() {
    switch (_normalizedStatus) {
      case 'completed':
        return 'مكتمل';

      case 'no_show':
        return ' منتهي';
      case 'confirmed':
        return 'مجاني';

      case 'pending':
      case 'انتظار الحجز':
        return 'انتظار الحجز';

      default:
        return _normalizedStatus;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final statusColor = _getStatusColor(context);

    final formattedDate = DateFormat(
      'EEEE، d MMMM yyyy',
      'ar',
    ).format(booking.bookingDate);

    final startMinutes = SlotGenerator.timeToMinutes(booking.startTime);

    final endMinutes = SlotGenerator.timeToMinutes(booking.endTime);

    final timeStr = SlotGenerator.formatSlotTime(
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );

    return PlayAnimationBuilder<Movie>(
      tween: MovieTween()
        ..tween(
          'y',
          Tween<double>(begin: 30, end: 0),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
        )
        ..tween(
          'scale',
          Tween<double>(begin: 0.97, end: 1),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
        )
        ..tween(
          'opacity',
          Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        ),
      duration: const Duration(milliseconds: 550),
      builder: (context, value, child) {
        final y = value.get('y') as double;
        final scale = value.get('scale') as double;
        final opacity = value.get('opacity') as double;

        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, y),
            child: Transform.scale(
              scale: scale,
              child: Card(
                margin: const EdgeInsets.only(bottom: 14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context.read<BookingBloc>(),
                          child: BookingDetailsPage(booking: booking),
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // اسم الملعب وحالة الحجز
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                                image: DecorationImage(
                                  image: AssetImage('assets/images/images.png'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                booking.fieldName ?? 'ملعب كرة قدم',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: statusColor.withValues(alpha: 0.28),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _getStatusText(),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // اسم اللاعب
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest.withValues(
                              alpha: 0.35,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colors.outlineVariant.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.person_rounded,
                                  color: colors.primary,
                                  size: 23,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'اسم اللاعب',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      booking.namePlaer ?? 'عميل محذوف',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // رمز الحجز
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: colors.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.confirmation_number_rounded,
                                  color: colors.primary,
                                  size: 23,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'رمز الحجز',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 5),
                                    SelectableText(
                                      booking.bookingCode,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: colors.primary,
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

                        const SizedBox(height: 18),

                        // التاريخ
                        _InfoRow(
                          icon: Icons.calendar_month_rounded,
                          text: formattedDate,
                        ),

                        const SizedBox(height: 12),

                        // الوقت والسعر
                        Row(
                          children: [
                            Expanded(
                              child: _InfoRow(
                                icon: Icons.access_time_rounded,
                                text: timeStr,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'متبقي:',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    '${(booking.price - booking.depositAmount).toStringAsFixed(0)} ريال',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        Divider(height: 1, color: colors.outlineVariant),

                        const SizedBox(height: 12),

                        // فتح التفاصيل
                        Row(
                          children: [
                            Icon(
                              Icons.receipt_long_rounded,
                              size: 17,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'اضغط لعرض تفاصيل الحجز',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
