
import 'package:equatable/equatable.dart';

class RevenueStatisticsEntity  extends Equatable{
  final double totalBookingValue;
  final double collectedAmount;
  final double depositAmount;
  final double remainingAmount;
  final int totalBookings;
  final int paidBookings;
  final int unpaidBookings;

  const RevenueStatisticsEntity({
    required this.totalBookingValue,
    required this.collectedAmount,
    required this.depositAmount,
    required this.remainingAmount,
    required this.totalBookings,
    required this.paidBookings,
    required this.unpaidBookings,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [totalBookingValue,
collectedAmount,
depositAmount,
remainingAmount,
totalBookings,
paidBookings,
unpaidBookings];
}
