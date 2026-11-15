
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_event.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_state.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_card.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/booking_loading_view.dart';
import 'package:adminplayzone/features/bookings/presentation/widgets/empty_bookings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookingListSection extends StatelessWidget {
  final String selectedDate;

  const BookingListSection({
    super.key,
    required this.selectedDate,
  });

  void _loadBookings(BuildContext context) {
    context.read<BookingBloc>().add(
      GetBookingsEvent(selected: selectedDate),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<BookingBloc>();

    final completed = bloc.stream.firstWhere(
      (state) => state is BookingsLoaded || state is BookingError,
    );

    _loadBookings(context);

    await completed;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        if (state is BookingLoading ||
            state is SearchBookingLoading) {
          return const BookingLoadingView();
        }

        if (state is SearchBookingSuccess) {
          final bookings = state.booking;

          if (bookings.isEmpty) {
            return const Center(
              child: Text('لا توجد حجوزات مطابقة لكود الحجز'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BookingCard(
                  booking: bookings[index],
                ),
              );
            },
          );
        }

        if (state is SearchBookingNotFound) {
          return const Center(
            child: Text('لم يتم العثور على حجز بهذا الكود'),
          );
        }

        if (state is SearchBookingError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                state.message,
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (state is BookingError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذر تحميل الحجوزات',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _loadBookings(context),
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is BookingsLoaded) {
          final bookings = state.bookings;

          if (bookings.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => _refresh(context),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.5,
                      child: const EmptyBookingsView(),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BookingCard(
                    booking: bookings[index],
                  ),
                );
              },
            ),
          );
        }

        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );
  }
}
