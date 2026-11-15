
import '../entities/statistics_overview_entity.dart';
import '../repositories/reports_repository.dart';

class GetStatisticsOverview {
  final ReportsRepository repository;

  GetStatisticsOverview(this.repository);

  Future<StatisticsOverviewEntity> call({
    required DateTime startDate,
    required DateTime endDate,
  })async {
    return await repository.getStatisticsOverview(
      startDate: startDate,
      endDate: endDate,
    );
  }
}
