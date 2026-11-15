
import 'package:equatable/equatable.dart';

abstract class ReportsEvent extends Equatable {
  const ReportsEvent();

  @override
  List<Object?> get props => [];
}

class LoadStatisticsOverview extends ReportsEvent {
  final DateTime startDate;
  final DateTime endDate;

  const LoadStatisticsOverview({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

class LoadRevenueStatistics extends ReportsEvent {
  final DateTime startDate;
  final DateTime endDate;

  const LoadRevenueStatistics({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

class LoadRevenueChart extends ReportsEvent {
  final DateTime startDate;
  final DateTime endDate;

  const LoadRevenueChart({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

class LoadFieldStatistics extends ReportsEvent {
  final DateTime startDate;
  final DateTime endDate;

  const LoadFieldStatistics({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

class LoadBookingsReport extends ReportsEvent {
  final DateTime startDate;
  final DateTime endDate;
  final String? status;

  const LoadBookingsReport({
    required this.startDate,
    required this.endDate,
    this.status,
  });

  @override
  List<Object?> get props => [startDate, endDate, status];
}

class LoadTopCustomers extends ReportsEvent {
  final DateTime startDate;
  final DateTime endDate;

  const LoadTopCustomers({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}
