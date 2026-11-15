
import 'package:adminplayzone/features/reports/domain/entities/revenue_chart_entity.dart';

class RevenueChartModel extends RevenueChartEntity {
  RevenueChartModel({
    required super.date,
    required super.amount,
    required super.bookingsCount,
  });

  factory RevenueChartModel.fromJson(Map<String, dynamic> json) {
    return RevenueChartModel(
      date: DateTime.parse(json['date'].toString()),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      bookingsCount: (json['bookings_count'] as num?)?.toInt() ?? 0,
    );
  }
}
