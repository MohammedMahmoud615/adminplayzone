import 'package:adminplayzone/features/blocked_periods/domain/entities/blocked_period_entity.dart';
import 'package:dartz/dartz.dart';
import '../repositories/blocked_period_repository.dart';

class AddBlockedPeriodUseCase {
  final BlockedPeriodRepository repository;

  AddBlockedPeriodUseCase({required this.repository});

  Future<Either<String, Unit>> call(BlockedPeriodEntity blockedPeriodEntity) {
    return repository.addBlockedPeriod(blockedPeriodEntity);
  }
}
