
import 'package:adminplayzone/features/reports/domain/entities/booking_report_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/field_statistics_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/revenue_statistics_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/statistics_overview_entity.dart';
import 'package:adminplayzone/features/reports/domain/entities/top_customer_entity.dart';
import 'package:adminplayzone/features/reports/presentation/blocs/bloc/reports_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:adminplayzone/features/reports/domain/use_cases/get_statistics_overview_use_case.dart';
import 'package:adminplayzone/features/reports/domain/use_cases/get_revenue_statistics_use_case.dart';
import 'package:adminplayzone/features/reports/domain/use_cases/get_field_statistics_use_case.dart';
import 'package:adminplayzone/features/reports/domain/use_cases/get_bookings_report_use_case.dart';
import 'package:adminplayzone/features/reports/domain/use_cases/get_top_customers_use_case.dart';

part 'reports_state.dart';

class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  final GetStatisticsOverview getStatisticsOverview;
  final GetRevenueStatisticsUseCase getRevenueStatistics;
  final GetFieldStatisticsUseCase getFieldStatistics;
  final GetBookingsReportUseCase getBookingsReport;
  final GetTopCustomersUseCase getTopCustomers;

  ReportsBloc({
    required this.getStatisticsOverview,
    required this.getRevenueStatistics,
    required this.getFieldStatistics,
    required this.getBookingsReport,
    required this.getTopCustomers,
  }) : super(ReportsInitial()) {
    on<LoadStatisticsOverview>(_onLoadStatisticsOverview);
    on<LoadRevenueStatistics>(_onLoadRevenueStatistics);
    on<LoadFieldStatistics>(_onLoadFieldStatistics);
    on<LoadBookingsReport>(_onLoadBookingsReport);
    on<LoadTopCustomers>(_onLoadTopCustomers);
  }

  Future<void> _onLoadStatisticsOverview(
    LoadStatisticsOverview event,
    Emitter<ReportsState> emit,
  ) async {
    emit(ReportsLoading());

    try {
      final result = await getStatisticsOverview(
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(StatisticsOverviewLoaded(result));
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  Future<void> _onLoadRevenueStatistics(
    LoadRevenueStatistics event,
    Emitter<ReportsState> emit,
  ) async {
    emit(ReportsLoading());

    try {
      final result = await getRevenueStatistics(
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(RevenueStatisticsLoaded(result));
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  Future<void> _onLoadFieldStatistics(
    LoadFieldStatistics event,
    Emitter<ReportsState> emit,
  ) async {
    emit(ReportsLoading());

    try {
      final result = await getFieldStatistics(
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(FieldStatisticsLoaded(result));
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  Future<void> _onLoadBookingsReport(
    LoadBookingsReport event,
    Emitter<ReportsState> emit,
  ) async {
    emit(ReportsLoading());

    try {
      final result = await getBookingsReport(
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(BookingsReportLoaded(result));
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }

  Future<void> _onLoadTopCustomers(
    LoadTopCustomers event,
    Emitter<ReportsState> emit,
  ) async {
    emit(ReportsLoading());

    try {
      final result = await getTopCustomers(
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(TopCustomersLoaded(result));
    } catch (e) {
      emit(ReportsError(e.toString()));
    }
  }
}
