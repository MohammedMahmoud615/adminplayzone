import 'package:adminplayzone/features/reports/domain/entities/field_statistics_entity.dart';
import 'package:adminplayzone/features/reports/domain/repositories/reports_repository.dart';

class GetFieldStatisticsUseCase {
  final ReportsRepository reportsRepository;

  GetFieldStatisticsUseCase({required this.reportsRepository});
  Future<List<FieldStatisticsEntity>> call({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return await reportsRepository.getFieldStatistics(
      startDate: startDate,
      endDate: endDate,
    );
  }
}
