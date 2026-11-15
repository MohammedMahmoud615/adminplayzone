import 'package:equatable/equatable.dart';

class BookingEntity extends Equatable {
  final String? id;
  final String fieldId;
  final String? userId;
  final DateTime bookingDate;
  final String startTime;
  final String endTime;
  final double price;
  final String status;
  final String? fieldName;
  final String bookingCode;
  final String? namePlaer;
  final double depositAmount;

  const BookingEntity({
    this.id,
    required this.fieldId,
     this.userId,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.price,
    required this.status,
    this.fieldName,
    required this.bookingCode,
     this.namePlaer, required this.depositAmount,
  });

  @override
  List<Object?> get props => [
    id,
    fieldId,
    userId,
    bookingDate,
    startTime,
    endTime,
    price,
    status,
    fieldName,
    bookingCode,
    namePlaer,depositAmount
  ];
}
