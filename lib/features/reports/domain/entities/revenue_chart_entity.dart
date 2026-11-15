
import 'package:equatable/equatable.dart';

class RevenueChartEntity extends Equatable{
  final DateTime date;
  final double amount;
  final int bookingsCount;

  const RevenueChartEntity({
    required this.date,
    required this.amount,
    required this.bookingsCount,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [date,
amount,
bookingsCount];
}
