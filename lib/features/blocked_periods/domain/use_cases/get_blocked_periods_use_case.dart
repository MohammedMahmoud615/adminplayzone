
import 'package:adminplayzone/features/blocked_periods/domain/entities/blocked_period_entity.dart';
import 'package:adminplayzone/features/blocked_periods/domain/repositories/blocked_period_repository.dart';
import 'package:dartz/dartz.dart';

class GetBlockedPeriodsUseCase {
  final BlockedPeriodRepository repository;

  GetBlockedPeriodsUseCase({
    required this.repository,
  });

  Future<Either<String, List<BlockedPeriodEntity>>> call() {
    return repository.getBlockedPeriods();
  }
}
