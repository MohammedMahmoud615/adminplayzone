import 'package:adminplayzone/features/blocked_periods/domain/repositories/blocked_period_repository.dart';
import 'package:dartz/dartz.dart';

class GetBookedSlotsUseCase {
  final BlockedPeriodRepository repository;

  GetBookedSlotsUseCase({required this.repository});
    Future<Either<String, List<Map<String, dynamic>>>> call(
  int fieldId,
  DateTime bookingDate,
)async {
    return await repository.getBookedSlots(fieldId, bookingDate);
  }
}
