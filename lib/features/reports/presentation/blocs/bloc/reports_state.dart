part of 'reports_bloc.dart';

sealed class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => [];
}

final class ReportsInitial extends ReportsState {}

final class ReportsLoading extends ReportsState {}

final class StatisticsOverviewLoaded extends ReportsState {
  final StatisticsOverviewEntity data;

  const StatisticsOverviewLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

final class RevenueStatisticsLoaded extends ReportsState {
  final RevenueStatisticsEntity data;

  const RevenueStatisticsLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

final class FieldStatisticsLoaded extends ReportsState {
  final List<FieldStatisticsEntity> data;

  const FieldStatisticsLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

final class BookingsReportLoaded extends ReportsState {
  final List<BookingReportEntity> data;

  const BookingsReportLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

final class TopCustomersLoaded extends ReportsState {
  final List<TopCustomerEntity> data;

  const TopCustomersLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

final class ReportsError extends ReportsState {
  final String message;

  const ReportsError(this.message);

  @override
  List<Object?> get props => [message];
}