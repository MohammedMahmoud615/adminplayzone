import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:adminplayzone/features/bookings/domain/repositories/booking_repository.dart';
import 'package:dartz/dartz.dart';

class SearchFieldUseCase {
  final BookingRepository bookingRepository;

  SearchFieldUseCase({required this.bookingRepository});
  Future<Either<Failuer, List< BookingEntity>>> call(String query) async {
    return await bookingRepository.searchField(query);
  }
}
