import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/core/network/network_info.dart';
import 'package:adminplayzone/features/bookings/data/data_sources/booking_remote_data_source.dart';
import 'package:adminplayzone/features/bookings/data/models/booking_model.dart';
import 'package:adminplayzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:adminplayzone/features/bookings/domain/repositories/booking_repository.dart';
import 'package:dartz/dartz.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  BookingRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failuer, List<BookingEntity>>> getBookings(
    String selected,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final bookings = await remoteDataSource.getBookings(selected);

        return Right(bookings);
      } catch (e) {
        print(e.toString());
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(ServerFailure('لا يوجد اتصال بالإنترنت'));
    }
  }

  @override
  Future<Either<Failuer, Unit>> updateBookings(int bookingId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.updateBookings(bookingId);

        return Right(unit);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(ServerFailure('لا يوجد اتصال بالإنترنت'));
    }
  }

  @override
  Future<Either<Failuer, List<BookingEntity>>> searchField(String query) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.searchField(query);
        return Right(result);
      } catch (e) {
        print(e.toString());
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return Left(ServerFailure('لا يوجد اتصال بالإنترنت'));
    }
  }
}
