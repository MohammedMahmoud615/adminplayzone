
import 'package:adminplayzone/features/reports/domain/entities/statistics_overview_entity.dart';

class StatisticsOverviewModel extends StatisticsOverviewEntity {
  StatisticsOverviewModel({
    required super.totalBookings,
    required super.confirmedBookings,
    required super.pendingBookings,
    required super.cancelledBookings,
    required super.totalCustomers,
    required super.totalBookingValue,
    required super.collectedAmount,
    required super.remainingAmount,
  });

  factory StatisticsOverviewModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return StatisticsOverviewModel(
      totalBookings: (json['total_bookings'] as num?)?.toInt() ?? 0,
      confirmedBookings:
          (json['confirmed_bookings'] as num?)?.toInt() ?? 0,
      pendingBookings: (json['pending_bookings'] as num?)?.toInt() ?? 0,
      cancelledBookings:
          (json['cancelled_bookings'] as num?)?.toInt() ?? 0,
      totalCustomers: (json['total_customers'] as num?)?.toInt() ?? 0,
      totalBookingValue:
          (json['total_booking_value'] as num?)?.toDouble() ?? 0.0,
      collectedAmount:
          (json['collected_amount'] as num?)?.toDouble() ?? 0.0,
      remainingAmount:
          (json['remaining_amount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
