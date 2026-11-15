
import 'package:adminplayzone/features/reports/domain/entities/booking_report_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/field_statistics_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/revenue_chart_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/revenue_statistics_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/statistics_overview_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/top_customer_entity.dart';
import 'package:adminplayzone/features/reports/domain/repositories/reports_repository.dart';
import 'package:adminplayzone/features/reports/data/data_sources/reports_remote_data_source.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  final ReportsRemoteDataSource remoteDataSource;

  ReportsRepositoryImpl(this.remoteDataSource);

  @override
  Future<StatisticsOverviewEntity> getStatisticsOverview({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return remoteDataSource.getStatisticsOverview(
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Future<RevenueStatisticsEntity> getRevenueStatistics({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return remoteDataSource.getRevenueStatistics(
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Future<List<RevenueChartEntity>> getRevenueChart({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return remoteDataSource.getRevenueChart(
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Future<List<FieldStatisticsEntity>> getFieldStatistics({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return remoteDataSource.getFieldStatistics(
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Future<List<BookingReportEntity>> getBookingsReport({
    required DateTime startDate,
    required DateTime endDate,
    String? status,
  }) {
    return remoteDataSource.getBookingsReport(
      startDate: startDate,
      endDate: endDate,
      status: status,
    );
  }
  @override
  Future<List<TopCustomerEntity>> getTopCustomers({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return remoteDataSource.getTopCustomers(
      startDate: startDate,
      endDate: endDate,
    );
  }
}
