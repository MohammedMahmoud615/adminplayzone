
import 'package:equatable/equatable.dart';

class BookingReportEntity extends Equatable{
  final String bookingId;
  final String bookingCode;
  final String customerName;
  final String fieldName;
  final DateTime bookingDate;
  final String startTime;
  final String endTime;
  final double bookingPrice;
  final double depositAmount;
  final double remainingAmount;
  final String status;

  const BookingReportEntity({
    required this.bookingId,
    required this.bookingCode,
    required this.customerName,
    required this.fieldName,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.bookingPrice,
    required this.depositAmount,
    required this.remainingAmount,
    required this.status,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [bookingId,
bookingCode,
customerName,
fieldName,
bookingDate,
startTime,
endTime,
bookingPrice,
depositAmount,
remainingAmount,
status];
}
