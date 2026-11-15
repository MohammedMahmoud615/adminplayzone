
import 'package:adminplayzone/features/bookings/domain/entities/booking_entity.dart';

class BookingModel extends BookingEntity {
  const BookingModel({
    super.id,
    required super.fieldId,
    super.userId,
    required super.bookingDate,
    required super.startTime,
    required super.endTime,
    required super.price,
    required super.status,
    super.namePlaer,
    super.fieldName,
    required super.bookingCode,
    required super.depositAmount,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    String? fieldName;
    String? namePlaer;

    if (json['field_name'] != null) {
      fieldName = json['field_name'].toString();
    } else if (json['fields'] is Map &&
        json['fields']['name'] != null) {
      fieldName = json['fields']['name'].toString();
    }

    if (json['profiles'] is Map &&
        json['profiles']['full_name'] != null) {
      final name = json['profiles']['full_name'].toString().trim();

      if (name.isNotEmpty) {
        namePlaer = name;
      }
    }

    return BookingModel(
      id: json['id']?.toString(),
      fieldId: json['field_id'].toString(),
      userId: json['user_id']?.toString(),
      bookingDate: DateTime.parse(
        json['booking_date'].toString(),
      ),
      startTime: json['start_time'].toString(),
      endTime: json['end_time'].toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? 'pending',
      fieldName: fieldName,
      namePlaer: namePlaer,
      bookingCode: json['booking_code']?.toString() ?? '',
      depositAmount:
          (json['deposit_amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
      'field_id': fieldId,
      'user_id': userId,
      'booking_date':
          '${bookingDate.year.toString().padLeft(4, '0')}-'
          '${bookingDate.month.toString().padLeft(2, '0')}-'
          '${bookingDate.day.toString().padLeft(2, '0')}',
      'start_time': startTime,
      'end_time': endTime,
      'price': price,
      'status': status,
      'deposit_amount': depositAmount,
      if (bookingCode.isNotEmpty) 'booking_code': bookingCode,
    };
  }
}
