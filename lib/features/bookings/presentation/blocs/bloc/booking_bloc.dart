import 'dart:async';

import 'package:adminplayzone/features/bookings/domain/use_cases/get_bookings_use_case.dart';
import 'package:adminplayzone/features/bookings/domain/use_cases/search_field_use_case.dart';
import 'package:adminplayzone/features/bookings/domain/use_cases/update_bookings_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'booking_event.dart';
import 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final GetUserBookingsUseCase getBookingsUseCase;
  final UpdateBookingsUseCase updateBookingsUseCase;
  final SearchFieldUseCase searchBookingUseCase;

  BookingBloc({
    required this.getBookingsUseCase,
    required this.updateBookingsUseCase, required this.searchBookingUseCase,
  }) : super(BookingInitial()) {
    on<GetBookingsEvent>(_onGetBookings);
    on<UpdateBookingsEvent>(_onUpdateBookings);
    on<SearchBookingEvent>(_onSearchBooking);
  }Future<void> _onSearchBooking(
  SearchBookingEvent event,
  Emitter<BookingState> emit,
) async {
  final query = event.query.trim();

  if (query.isEmpty) return;

  print('🔎 البحث عن كود الحجز: $query');

  emit(const SearchBookingLoading());

  try {
    final result = await searchBookingUseCase(query);

    result.fold(
      (failure) {
        print('❌ خطأ البحث: ${failure.message}');
        emit(SearchBookingError(failure.message));
      },
      (bookings) {
        print('✅ عدد الحجوزات المطابقة: ${bookings.length}');

        if (bookings.isEmpty) {
          emit(SearchBookingNotFound());
        } else {
          print('📦 الحجوزات: ${bookings.map((b) => b.bookingCode).toList()}');
          emit(SearchBookingSuccess(bookings));
        }
      },
    );
  } catch (e, stackTrace) {
    print('❌ استثناء البحث: $e');
    print(stackTrace);
    emit(SearchBookingError('فشل البحث: $e'));
  }
}
  Future<void> _onGetBookings(
    GetBookingsEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());

    try {
      final result = await getBookingsUseCase(event.selected);

      result.fold(
        (failure) {
          emit(BookingError(message: failure.message));
        },
        (bookings) {
          emit(BookingsLoaded(bookings: bookings));
        },
      );
    } catch (e) {
      emit(BookingError(message: e.toString()));
    }
  }

Future<void> _onUpdateBookings(
  UpdateBookingsEvent event,
  Emitter<BookingState> emit,
) async {
  emit(BookingUpdating(bookingId: event.bookingId));

  try {
    final result = await updateBookingsUseCase(event.bookingId)
        .timeout(const Duration(seconds: 15));

    result.fold(
      (failure) {
        emit(BookingError(message: failure.message));
      },
      (_) {
        emit(BookingUpdateSuccess(bookingId: event.bookingId));
      },
    );
  } on TimeoutException {
    emit(
      const BookingError(
        message: 'انتهت مهلة تحديث الحجز. تحقق من الاتصال.',
      ),
    );
  } catch (e) {
    emit(
      BookingError(message: 'فشل تحديث الحجز: $e'),
    );
  }
}
}
