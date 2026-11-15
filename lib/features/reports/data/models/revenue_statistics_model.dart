
import 'package:adminplayzone/features/reports/domain/entities/revenue_statistics_entity.dart';

class RevenueStatisticsModel extends RevenueStatisticsEntity {
  RevenueStatisticsModel({
    required super.totalBookingValue,
    required super.collectedAmount,
    required super.depositAmount,
    required super.remainingAmount,
    required super.totalBookings,
    required super.paidBookings,
    required super.unpaidBookings,
  });

  factory RevenueStatisticsModel.fromJson(Map<String, dynamic> json) {
    return RevenueStatisticsModel(
      totalBookingValue:
          (json['total_booking_value'] as num?)?.toDouble() ?? 0.0,
      collectedAmount:
          (json['collected_amount'] as num?)?.toDouble() ?? 0.0,
      depositAmount:
          (json['deposit_amount'] as num?)?.toDouble() ?? 0.0,
      remainingAmount:
          (json['remaining_amount'] as num?)?.toDouble() ?? 0.0,
      totalBookings: (json['total_bookings'] as num?)?.toInt() ?? 0,
      paidBookings: (json['paid_bookings'] as num?)?.toInt() ?? 0,
      unpaidBookings: (json['unpaid_bookings'] as num?)?.toInt() ?? 0,
    );
  }
}
