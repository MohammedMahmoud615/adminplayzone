import 'package:equatable/equatable.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

class GetBookingsEvent extends BookingEvent {
  final String selected;
  const GetBookingsEvent({required this.selected});
    @override
  List<Object?> get props => [selected];
}class UpdateBookingsEvent extends BookingEvent {
  final int bookingId;

  const UpdateBookingsEvent({
    required this.bookingId,
  });

  @override
  List<Object?> get props => [bookingId];
}

class SearchBookingEvent extends BookingEvent {
  final String query;

  const SearchBookingEvent(this.query);

  @override
  List<Object?> get props => [query];
}
