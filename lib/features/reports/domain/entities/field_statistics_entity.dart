
import 'package:equatable/equatable.dart';

class FieldStatisticsEntity  extends Equatable{
  final String fieldId;
  final String fieldName;
  final int totalBookings;
  final double totalBookingValue;
  final double collectedAmount;
  final double occupancyPercentage;

  const FieldStatisticsEntity({
    required this.fieldId,
    required this.fieldName,
    required this.totalBookings,
    required this.totalBookingValue,
    required this.collectedAmount,
    required this.occupancyPercentage,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [fieldId,
fieldName,
totalBookings,
totalBookingValue,
collectedAmount,
occupancyPercentage];
}
