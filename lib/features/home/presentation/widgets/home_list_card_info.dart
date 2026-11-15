import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_event.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_state.dart';
import 'package:adminplayzone/features/home/presentation/widgets/home_card_info.dart';
import 'package:adminplayzone/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class HomListCardInfo extends StatelessWidget {
  const HomListCardInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookingBloc>()
        ..add(
          GetBookingsEvent(selected: 'pending'
          ),
        ),
      child: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          if (state is BookingLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is BookingsLoaded) {
            final bookings = state.bookings;

            // حساب إيرادات حجوزات اليوم
            final totalRevenue = bookings.fold<double>(
              0,
              (total, booking) => total + booking.depositAmount,
            );

            // تنسيق الأرقام بفواصل الآلاف
            final formattedRevenue = NumberFormat(
              '#,##0.##',
              'en',
            ).format(totalRevenue);

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: HomeCardInfo(
                    title: 'حجوزات اليوم',
                    text: bookings.length.toString(),
                    icon: const Icon(
                      Icons.fiber_manual_record,
                      size: 12,
                      color: Colors.green,
                    ),
                    type: 'حجز',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: HomeCardInfo(
                    title: 'إيراد اليوم',
                    text: formattedRevenue,
                    icon: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Colors.amber,
                    ),
                    type: 'ر.ي',
                  ),
                ),
              ],
            );
          }

          if (state is BookingError) {
            return const Center(
              child: Text('تعذر تحميل إحصائيات اليوم'),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
