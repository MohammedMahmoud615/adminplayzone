
import 'package:adminplayzone/core/theme/app_colors.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_event.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_state.dart';
import 'package:adminplayzone/features/home/presentation/widgets/home_card_bookings.dart';
import 'package:adminplayzone/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeListBookings extends StatelessWidget {
  const HomeListBookings({super.key});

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
            return const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              ),
            );
          }

          if (state is BookingsLoaded) {
        // ترتيب الحجوزات من الأحدث إلى الأقدم
final sortedBookings = state.bookings.toList()
  ..sort((a, b) {
    final dateCompare = b.bookingDate.compareTo(a.bookingDate);

    if (dateCompare != 0) {
      return dateCompare;
    }

    return b.startTime.compareTo(a.startTime);
  });

// عرض أحدث 4 حجوزات فقط
final bookings = sortedBookings.take(4).toList();

            if (bookings.isEmpty) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('لا توجد حجوزات اليوم'),
                  ),
                ),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  // عنوان القسم
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(
                        8,
                        18,
                        8,
                        10,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'أحدث الحجوزات',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium,
                          ),
                        ],
                      ),
                    );
                  }

                  final bookingIndex = index - 1;

                  // إضافة مسافة بين البطاقات
                  if (bookingIndex.isOdd) {
                    return const SizedBox(height: 10);
                  }

                  final booking = bookings[bookingIndex ~/ 2];

                  return HomeCardBookings(
                    nameField: booking.fieldName ?? 'ملعب كرة قدم',
                    namePlayer:
                        booking.namePlaer ?? 'اسم اللاعب غير متوفر',
                    startTime: booking.startTime,
                    endTime: booking.endTime,
                    prise: booking.price,
                  );
                },
                childCount: 1 + (bookings.length * 2 - 1),
              ),
            );
          }

          if (state is BookingError) {
            return const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text('تعذر تحميل الحجوزات'),
                ),
              ),
            );
          }

          return const SliverToBoxAdapter(
            child: SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
