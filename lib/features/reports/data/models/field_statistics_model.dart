
import 'package:adminplayzone/features/reports/domain/entities/field_statistics_entity.dart';

class FieldStatisticsModel extends FieldStatisticsEntity {
  FieldStatisticsModel({
    required super.fieldId,
    required super.fieldName,
    required super.totalBookings,
    required super.totalBookingValue,
    required super.collectedAmount,
    required super.occupancyPercentage,
  });

  factory FieldStatisticsModel.fromJson(Map<String, dynamic> json) {
    return FieldStatisticsModel(
      fieldId: json['field_id'].toString(),
      fieldName: json['field_name']?.toString() ?? '',
      totalBookings: (json['total_bookings'] as num?)?.toInt() ?? 0,
      totalBookingValue:
          (json['total_booking_value'] as num?)?.toDouble() ?? 0,
      collectedAmount:
          (json['collected_amount'] as num?)?.toDouble() ?? 0,
      occupancyPercentage:
          (json['occupancy_percentage'] as num?)?.toDouble() ?? 0,
    );
  }
}
