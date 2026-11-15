import 'package:adminplayzone/features/reports/domain/entities/booking_report_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/field_statistics_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/revenue_statistics_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/statistics_overview_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/top_customer_entity.dart';

abstract class ReportsRepository {
  Future<StatisticsOverviewEntity> getStatisticsOverview({
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<RevenueStatisticsEntity> getRevenueStatistics({
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<List<TopCustomerEntity>> getTopCustomers({
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<List<FieldStatisticsEntity>> getFieldStatistics({
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<List<BookingReportEntity>> getBookingsReport({
    required DateTime startDate,
    required DateTime endDate,
  });
}