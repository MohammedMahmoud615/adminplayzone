
import 'package:adminplayzone/features/reports/domain/entities/booking_report_entity.dart';

class BookingReportModel extends BookingReportEntity {
  BookingReportModel({
    required super.bookingId,
    required super.bookingCode,
    required super.customerName,
    required super.fieldName,
    required super.bookingDate,
    required super.startTime,
    required super.endTime,
    required super.bookingPrice,
    required super.depositAmount,
    required super.remainingAmount,
    required super.status,
  });

  factory BookingReportModel.fromJson(Map<String, dynamic> json) {
    return BookingReportModel(
      bookingId: json['booking_id'].toString(),
      bookingCode: json['booking_code']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? '',
      fieldName: json['field_name']?.toString() ?? '',
      bookingDate: DateTime.parse(json['booking_date'].toString()),
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      bookingPrice: (json['booking_price'] as num?)?.toDouble() ?? 0,
      depositAmount: (json['deposit_amount'] as num?)?.toDouble() ?? 0,
      remainingAmount: (json['remaining_amount'] as num?)?.toDouble() ?? 0,
      status: json['status']?.toString() ?? '',
    );
  }
}
