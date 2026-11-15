
import 'package:dartz/dartz.dart';
import '../repositories/blocked_period_repository.dart';

class DeleteBlockedPeriodUseCase {
  final BlockedPeriodRepository repository;

  DeleteBlockedPeriodUseCase({required this.repository});

  Future<Either<String, Unit>> call({
    required int id,
  }) {
    return repository.deleteBlockedPeriod(id: id);
  }
}
