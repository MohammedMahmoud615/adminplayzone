import 'package:adminplayzone/features/blocked_periods/domain/entities/blocked_period_entity.dart';
import 'package:dartz/dartz.dart';

abstract class BlockedPeriodRepository {
  /// جلب جميع فترات التجميد
  Future<Either<String, List<BlockedPeriodEntity>>> getBlockedPeriods();

  /// إضافة فترة تجميد جديدة
  Future<Either<String, Unit>> addBlockedPeriod(
    BlockedPeriodEntity blockedPeriodEntity,
  );

  /// حذف فترة تجميد
  Future<Either<String, Unit>> deleteBlockedPeriod({required int id});

  /// جلب الملاعب لاستخدامها في قائمة الاختيار
  Future<Either<String, List<Map<String, dynamic>>>> getFields();
  Future<Either<String, List<Map<String, dynamic>>>> getBookedSlots(
  int fieldId,
  DateTime bookingDate,
);
}
