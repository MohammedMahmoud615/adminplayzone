import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/bookings/domain/repositories/booking_repository.dart';
import 'package:dartz/dartz.dart';

class UpdateBookingsUseCase {
  final BookingRepository bookingRepository;

  UpdateBookingsUseCase({required this.bookingRepository});
  Future<Either<Failuer, Unit>> call(int BookingId) async {
    return bookingRepository.updateBookings(BookingId);
  }
}
