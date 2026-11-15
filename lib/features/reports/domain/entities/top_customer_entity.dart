
import 'package:equatable/equatable.dart';

class TopCustomerEntity extends Equatable {
  final String userId;
  final String customerName;
  final int totalBookings;
  final double totalBookingValue;
  final double totalPaid;
  final DateTime? lastBookingDate;

  const TopCustomerEntity({
    required this.userId,
    required this.customerName,
    required this.totalBookings,
    required this.totalBookingValue,
    required this.totalPaid,
    this.lastBookingDate,
  });

  @override
  List<Object?> get props => [userId,
customerName,
totalBookings,
totalBookingValue,
totalPaid,
lastBookingDate];
}
