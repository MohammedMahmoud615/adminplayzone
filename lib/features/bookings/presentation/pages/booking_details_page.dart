import 'package:adminplayzone/core/utils/slot_generator.dart';
import 'package:adminplayzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_event.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_details/booking_details_common.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_details/booking_details_header.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_details/booking_payment_card.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_details/booking_schedule_card.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_details/booking_ticket_card.dart';
import 'package:adminplayzone/page_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;

class BookingDetailsPage extends StatelessWidget {
  const BookingDetailsPage({super.key, required this.booking});

  final BookingEntity booking;

  String get _normalizedStatus => booking.status.trim().toLowerCase();

  bool get _isPending =>
      _normalizedStatus == 'pending' ||
      booking.status.trim() == 'جاري الموافقه';

  bool get completed =>
      _normalizedStatus == 'completed' || booking.status.trim() == 'مكتمل';
  bool get _isConfirmed =>
      _normalizedStatus == 'confirmed' || booking.status.trim() == 'مجاني';

  bool get no_show =>
      _normalizedStatus == 'no_show' || booking.status.trim() == 'منتهي';
  Color _statusColor(ColorScheme colors) {
    if (_isPending) return Colors.orange;
    if (completed) return colors.primary;
    if (no_show) return Colors.blueGrey;
    if (_isConfirmed) return Colors.blue;

    return colors.onSurfaceVariant;
  }

  String _statusText() {
    if (_isPending) return 'بانتظار التأكيد';
    if (completed) return 'مكتمل';
    if (no_show) return 'منتهي';
    if (_isConfirmed) return 'مجاني';

    return booking.status;
  }

  IconData _statusIcon() {
    if (_isPending) return Icons.hourglass_top_rounded;
    if (completed) return Icons.verified_rounded;
    if (no_show) return Icons.task_alt_rounded;
    if (_isConfirmed) return Icons.card_giftcard;

    return Icons.info_outline_rounded;
  }

  String _statusMessage() {
    if (_isPending) {
      return 'الحجز بانتظار التأكيد من الإدارة.';
    }

    if (completed) {
      return 'تم تأكيد الحجز. احتفظ برمز الحجز عند الحاجة.';
    }

    if (no_show) {
      return 'اكتمل هذا الحجز.';
    }
    if (_isConfirmed) {
      return 'الحجز بانتظار التأكيد من الإدارة.';
    }

    return 'حالة الحجز غير معروفة.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final statusColor = _statusColor(colors);

    final formattedDate = DateFormat(
      'EEEE، d MMMM yyyy',
      'ar',
    ).format(booking.bookingDate);

    final startMinutes = SlotGenerator.timeToMinutes(booking.startTime);

    final endMinutes = SlotGenerator.timeToMinutes(booking.endTime);

    final time = SlotGenerator.formatSlotTime(
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );

    final hideBookingCode = no_show;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'تفاصيل الحجز',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              BookingDetailsHeader(
                fieldName: booking.fieldName ?? 'ملعب كرة قدم',
                statusText: _statusText(),
                statusColor: statusColor,
                statusIcon: _statusIcon(),
              ),
              const SizedBox(height: 26),

              const BookingDetailsSectionTitle(
                title: 'موعد الحجز',
                icon: Icons.event_note_rounded,
              ),
              const SizedBox(height: 14),

              BookingScheduleCard(formattedDate: formattedDate, time: time),
              const SizedBox(height: 26),

              const BookingDetailsSectionTitle(
                title: 'ملخص الدفع',
                icon: Icons.account_balance_wallet_outlined,
              ),
              const SizedBox(height: 14),

              BookingPaymentCard(
                title: 'إجمالي قيمة الحجز',
                amount: booking.price,
              ),
              const SizedBox(height: 14),

              BookingPaymentCard(
                title: 'المدفوع',
                amount: booking.depositAmount,
              ),
              const SizedBox(height: 26),

              const BookingDetailsSectionTitle(
                title: 'تذكرة الحجز',
                icon: Icons.confirmation_number_outlined,
              ),
              const SizedBox(height: 14),

              BookingTicketCard(
                bookingCode: booking.bookingCode,
                hideBookingCode: hideBookingCode,
                statusIcon: _statusIcon(),
                statusColor: statusColor,
                statusMessage: _statusMessage(),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _isPending
            ? SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(
                      top: BorderSide(color: colors.outlineVariant),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        if (booking.id == null) return;

                        context.read<BookingBloc>().add(
                          UpdateBookingsEvent(
                            bookingId: int.parse(booking.id!),
                          ),
                        );

                        context.read<BookingBloc>().add(
                          GetBookingsEvent(selected: booking.status),
                        );

                        Navigator.push(context,DialogRoute(context: context, builder: (context) => PageNavigationBar(),));

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم إرسال طلب تأكيد الحجز'),
                          ),
                        );
                      },
                      child: Text(
                        'تأكيد الحجز',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
