
import 'package:adminplayzone/features/reports/domain/entities/top_customer_entity.dart';

class TopCustomerModel extends TopCustomerEntity {
  const TopCustomerModel({
    required super.userId,
    required super.customerName,
    required super.totalBookings,
    required super.totalBookingValue,
    required super.totalPaid,
    super.lastBookingDate,
  });

  factory TopCustomerModel.fromJson(Map<String, dynamic> json) {
    return TopCustomerModel(
      userId: json['user_id']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? 'غير معروف',
      totalBookings: _toInt(json['total_bookings']),
      totalBookingValue: _toDouble(json['total_booking_value']),
      totalPaid: _toDouble(json['total_paid']),
      lastBookingDate: json['last_booking_date'] != null
          ? DateTime.tryParse(json['last_booking_date'].toString())
          : null,
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}
