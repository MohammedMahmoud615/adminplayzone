import 'package:adminplayzone/features/reports/domain/entities/revenue_statistics_entity.dart';
import 'package:adminplayzone/features/reports/domain/repositories/reports_repository.dart';

class GetRevenueStatisticsUseCase {
  final ReportsRepository reportsRepository;

  GetRevenueStatisticsUseCase({required this.reportsRepository});
  Future<RevenueStatisticsEntity> call({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return reportsRepository.getRevenueStatistics(
      startDate: startDate,
      endDate: endDate,
    );
  }
}
