
import 'package:equatable/equatable.dart';
import 'package:adminplayzone/features/bookings/domain/entities/booking_entity.dart';

abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingsLoaded extends BookingState {
  final List<BookingEntity> bookings;

  const BookingsLoaded({required this.bookings});

  @override
  List<Object?> get props => [bookings];
}

// تحميل خاص بتحديث حجز محدد
class BookingUpdating extends BookingState {
  final int bookingId;

  const BookingUpdating({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}

class BookingUpdateSuccess extends BookingState {
  final int bookingId;

  const BookingUpdateSuccess({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}

class BookingError extends BookingState {
  final String message;

  const BookingError({required this.message});

  @override
  List<Object?> get props => [message];
}
class SearchBookingLoading extends BookingState {
  const SearchBookingLoading();
}

class SearchBookingSuccess extends BookingState {
  final List<BookingEntity> booking;

  const SearchBookingSuccess(this.booking);

  @override
  List<Object?> get props => [booking];
}

class SearchBookingNotFound extends BookingState {
  const SearchBookingNotFound();
}

class SearchBookingError extends BookingState {
  final String message;

  const SearchBookingError(this.message);

  @override
  List<Object?> get props => [message];
}
