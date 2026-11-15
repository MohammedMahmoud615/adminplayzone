
import 'package:dartz/dartz.dart';
import '../repositories/blocked_period_repository.dart';

class GetFieldsUseCase {
  final BlockedPeriodRepository repository;

  GetFieldsUseCase({required this.repository});

  Future<Either<String, List<Map<String, dynamic>>>> call() {
    return repository.getFields();
  }
}
