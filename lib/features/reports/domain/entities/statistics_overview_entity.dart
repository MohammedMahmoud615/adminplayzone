
import 'package:equatable/equatable.dart';

class StatisticsOverviewEntity extends Equatable {
  final int totalBookings;
  final int confirmedBookings;
  final int pendingBookings;
  final int cancelledBookings;
  final int totalCustomers;
  final double totalBookingValue;
  final double collectedAmount;
  final double remainingAmount;

  const StatisticsOverviewEntity({
    required this.totalBookings,
    required this.confirmedBookings,
    required this.pendingBookings,
    required this.cancelledBookings,
    required this.totalCustomers,
    required this.totalBookingValue,
    required this.collectedAmount,
    required this.remainingAmount,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [totalBookings,
confirmedBookings,
pendingBookings,
cancelledBookings,
totalCustomers,
totalBookingValue,
collectedAmount,
remainingAmount];
}
