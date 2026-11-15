
import 'package:adminplayzone/features/blocked_periods/data/data_sources/blocked_period_remote_data_source.dart';
import 'package:adminplayzone/features/blocked_periods/data/models/blocked_period_model.dart';
import 'package:adminplayzone/features/blocked_periods/domain/entities/blocked_period_entity.dart';
import 'package:adminplayzone/features/blocked_periods/domain/repositories/blocked_period_repository.dart';
import 'package:dartz/dartz.dart';

class BlockedPeriodRepositoryImpl implements BlockedPeriodRepository {
  final BlockedPeriodRemoteDataSource remoteDataSource;

  BlockedPeriodRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<Either<String, List<BlockedPeriodEntity>>> getBlockedPeriods() async {
    try {
      final periods = await remoteDataSource.getBlockedPeriods();
      return Right(periods);
    } catch (e) {
      return Left(_getErrorMessage(e));
    }
  }

  @override
  Future<Either<String, Unit>> addBlockedPeriod(
    BlockedPeriodEntity blockedPeriod,
  ) async {
    try {
      final model = BlockedPeriodModel(
        id: blockedPeriod.id,
        fieldId: blockedPeriod.fieldId,
        fieldName: blockedPeriod.fieldName,
        startDate: blockedPeriod.startDate,
        endDate: blockedPeriod.endDate,
        startTime: blockedPeriod.startTime,
        endTime: blockedPeriod.endTime,
        reason: blockedPeriod.reason,
        repeatWeekdays: blockedPeriod.repeatWeekdays,
      );

      await remoteDataSource.addBlockedPeriod(model);

      return const Right(unit);
    } catch (e) {
      return Left(_getErrorMessage(e));
    }
  }

  @override
  Future<Either<String, Unit>> deleteBlockedPeriod({
    required int id,
  }) async {
    try {
      await remoteDataSource.deleteBlockedPeriod(id: id);
      return const Right(unit);
    } catch (e) {
      return Left(_getErrorMessage(e));
    }
  }

  @override
  Future<Either<String, List<Map<String, dynamic>>>> getFields() async {
    try {
      final fields = await remoteDataSource.getFields();
      return Right(fields);
    } catch (e) {
      return Left(_getErrorMessage(e));
    }
  }
String _getErrorMessage(Object error) {
  final message = error.toString();


  if (message.contains('BLOCKED_PERIOD_OVERLAP')) {
    return 'لا يمكن تجميد الفترة لأنها تتداخل مع فترة مجمدة أخرى.';
  }

  if (message.contains('BLOCKED_PERIOD_CONFLICTS_WITH_BOOKING')) {
    return 'يوجد حجز مسبق يتعارض مع الفترة المطلوبة.';
  }

  return message.replaceFirst('Exception: ', '');
}
@override
Future<Either<String, List<Map<String, dynamic>>>> getBookedSlots(
  int fieldId,
  DateTime bookingDate,
) async {
  try {
    final slots = await remoteDataSource.getBookedSlots(
      fieldId: fieldId,
      bookingDate: bookingDate,
    );

    return Right(slots);
  } catch (e) {
    return Left(_getErrorMessage(e));
  }
}
}
