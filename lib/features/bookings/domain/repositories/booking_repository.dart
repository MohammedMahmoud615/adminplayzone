import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:dartz/dartz.dart';

abstract class BookingRepository {
  Future<Either<Failuer, List<BookingEntity>>> getBookings(String selected);
    Future<Either<Failuer, Unit>> updateBookings(int BookingId );

    Future<Either<Failuer,List <BookingEntity >>> searchField(String query  );

    


}
