import 'package:adminplayzone/core/network/network_info.dart';

import 'package:adminplayzone/features/app_config/data/data_sources/app_config_data_source.dart';
import 'package:adminplayzone/features/app_config/data/repositories_impl/app_config_repository_impl.dart';
import 'package:adminplayzone/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:adminplayzone/features/app_config/domain/use_cases/app_config_user_case.dart';
import 'package:adminplayzone/features/app_config/presentation/blocs/bloc/app_config_bloc.dart';

import 'package:adminplayzone/features/auth/data/data_sources/login_data_source.dart';
import 'package:adminplayzone/features/auth/data/repositories_impl/login_repository_impl.dart';
import 'package:adminplayzone/features/auth/domain/repositories/login_repository.dart';
import 'package:adminplayzone/features/auth/domain/use_cases/login_user_case.dart';
import 'package:adminplayzone/features/auth/presentation/blocs/login/login_bloc.dart';

import 'package:adminplayzone/features/blocked_periods/data/data_sources/blocked_period_remote_data_source.dart';
import 'package:adminplayzone/features/blocked_periods/data/repositories_impl/blocked_period_repository_impl.dart';
import 'package:adminplayzone/features/blocked_periods/domain/repositories/blocked_period_repository.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/add_blocked_period_use_case.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/delete_blocked_period_use_case.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/get_blocked_periods_use_case.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/get_booked_slots_use_case.dart';
import 'package:adminplayzone/features/blocked_periods/domain/use_cases/get_fields_use_case.dart';
import 'package:adminplayzone/features/blocked_periods/presentation/blocs/bloc/blocked_period_bloc.dart';

import 'package:adminplayzone/features/bookings/data/data_sources/booking_remote_data_source.dart';
import 'package:adminplayzone/features/bookings/data/repositories_impl/booking_repository_impl.dart';
import 'package:adminplayzone/features/bookings/domain/repositories/booking_repository.dart';
import 'package:adminplayzone/features/bookings/domain/use_cases/get_bookings_use_case.dart';
import 'package:adminplayzone/features/bookings/domain/use_cases/search_field_use_case.dart';
import 'package:adminplayzone/features/bookings/domain/use_cases/update_bookings_use_case.dart';
import 'package:adminplayzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';

import 'package:adminplayzone/features/employees/data/data_sources/employees_remote_data_source.dart';
import 'package:adminplayzone/features/employees/data/repositories_impl/employees_repository_impl.dart';
import 'package:adminplayzone/features/employees/domain/use_cases/employees_usecases.dart';
import 'package:adminplayzone/features/employees/domain/repositories/employees_repository.dart';
import 'package:adminplayzone/features/employees/presentation/blocs/bloc/employees_bloc.dart';

import 'package:adminplayzone/features/field/data/data_sources/field_data_sourse.dart';
import 'package:adminplayzone/features/field/data/repositories_impl/field_reopsitory_impl.dart';
import 'package:adminplayzone/features/field/domain/repositories/field_reopsitory.dart';
import 'package:adminplayzone/features/field/domain/use_cases/add_field_use_case.dart';
import 'package:adminplayzone/features/field/domain/use_cases/get_all_filds_use_case.dart';
import 'package:adminplayzone/features/field/domain/use_cases/update_field_use_case.dart';
import 'package:adminplayzone/features/field/presentation/blocs/bloc/field_bloc.dart';

import 'package:adminplayzone/features/notifications/data/data_sources/notification_remote_data_source.dart';
import 'package:adminplayzone/features/notifications/data/repositories_impl/notification_repository_impl.dart';
import 'package:adminplayzone/features/notifications/domain/repositories/notification_repository.dart';
import 'package:adminplayzone/features/notifications/domain/send_announcement_use_case.dart';
import 'package:adminplayzone/features/notifications/presentation/blocs/bloc/notification_bloc.dart';

import 'package:adminplayzone/features/reports/data/data_sources/reports_remote_data_source.dart';
import 'package:adminplayzone/features/reports/data/repositories_impl/reports_repository_impl.dart';
import 'package:adminplayzone/features/reports/domain/repositories/reports_repository.dart';
import 'package:adminplayzone/features/reports/domain/use_cases/get_bookings_report_use_case.dart';
import 'package:adminplayzone/features/reports/domain/use_cases/get_field_statistics_use_case.dart';
import 'package:adminplayzone/features/reports/domain/use_cases/get_revenue_statistics_use_case.dart';
import 'package:adminplayzone/features/reports/domain/use_cases/get_statistics_overview_use_case.dart';
import 'package:adminplayzone/features/reports/domain/use_cases/get_top_customers_use_case.dart';
import 'package:adminplayzone/features/reports/presentation/blocs/bloc/reports_bloc.dart';

import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ==================== External ====================

  sl.registerLazySingleton<SupabaseClient>(
    () => Supabase.instance.client,
  );

  // UUID
  sl.registerLazySingleton<Uuid>(
    () => Uuid(),
  );

  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfo(),
  );

  // ==================== Data Sources ====================

  sl.registerLazySingleton<LoginDataSource>(
    () => LoginDataSourceImpl(
      supabase: sl(),
    ),
  );

  sl.registerLazySingleton<FieldDataSourse>(
    () => FieldDataSourseImple(
      supabase: sl(),
    ),
  );

  sl.registerLazySingleton<AppConfigDataSource>(
    () => AppConfigDataSourceImpl(
      supabase: sl<SupabaseClient>(),
    ),
  );

  sl.registerLazySingleton<BookingRemoteDataSource>(
    () => BookingRemoteDataSourceImpl(
      supabase: sl(),
    ),
  );

  sl.registerLazySingleton<ReportsRemoteDataSource>(
    () => ReportsRemoteDataSourceImpl(
      sl(),
    ),
  );

  sl.registerLazySingleton<BlockedPeriodRemoteDataSource>(
    () => BlockedPeriodRemoteDataSource(
      supabase: sl<SupabaseClient>(),
    ),
  );

  sl.registerLazySingleton<EmployeesRemoteDataSource>(
    () => EmployeesRemoteDataSourceImpl(
      supabase: sl<SupabaseClient>(),
    ),
  );

  // Notifications Data Source
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(
      supabase: sl<SupabaseClient>(),
      uuid: sl<Uuid>(),
    ),
  );

  // ==================== Repositories ====================

  sl.registerLazySingleton<LoginRepository>(
    () => LoginRepositoryImpl(
      loginDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton<FieldReopsitory>(
    () => FieldReopsitoryImpl(
      fieldDataSourse: sl(),
    ),
  );

  sl.registerLazySingleton<AppConfigRepository>(
    () => AppConfigRepositoryImpl(
      appConfigDataSource: sl(),
    ),
  );

  sl.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton<ReportsRepository>(
    () => ReportsRepositoryImpl(
      sl(),
    ),
  );

  sl.registerLazySingleton<BlockedPeriodRepository>(
    () => BlockedPeriodRepositoryImpl(
      remoteDataSource: sl<BlockedPeriodRemoteDataSource>(),
    ),
  );

  sl.registerLazySingleton<EmployeesRepository>(
    () => EmployeesRepositoryImpl(
      remoteDataSource: sl<EmployeesRemoteDataSource>(),
    ),
  );

  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      remoteDataSource: sl<NotificationRemoteDataSource>(),
    ),
  );

  // ==================== Use Cases ====================

  sl.registerLazySingleton<LoginUserCase>(
    () => LoginUserCase(
      loginRepository: sl(),
    ),
  );

  sl.registerLazySingleton<GetAllFildsUseCase>(
    () => GetAllFildsUseCase(
      fieldReopsitory: sl(),
    ),
  );

  sl.registerLazySingleton<AddFieldUseCase>(
    () => AddFieldUseCase(
      fieldReopsitory: sl(),
    ),
  );

  sl.registerLazySingleton<UpdateFieldUseCase>(
    () => UpdateFieldUseCase(
      fieldReopsitory: sl(),
    ),
  );

  sl.registerLazySingleton<SearchFieldUseCase>(
    () => SearchFieldUseCase(
      bookingRepository: sl(),
    ),
  );

  sl.registerLazySingleton<GetUserBookingsUseCase>(
    () => GetUserBookingsUseCase(
      bookingRepository: sl(),
    ),
  );

  sl.registerLazySingleton<UpdateBookingsUseCase>(
    () => UpdateBookingsUseCase(
      bookingRepository: sl(),
    ),
  );

  sl.registerLazySingleton<AppConfigUserCase>(
    () => AppConfigUserCase(
      appConfigRepository: sl(),
    ),
  );

  sl.registerLazySingleton<GetBookingsReportUseCase>(
    () => GetBookingsReportUseCase(
      reportsRepository: sl(),
    ),
  );

  sl.registerLazySingleton<GetFieldStatisticsUseCase>(
    () => GetFieldStatisticsUseCase(
      reportsRepository: sl(),
    ),
  );

  sl.registerLazySingleton<GetRevenueStatisticsUseCase>(
    () => GetRevenueStatisticsUseCase(
      reportsRepository: sl(),
    ),
  );

  sl.registerLazySingleton<GetStatisticsOverview>(
    () => GetStatisticsOverview(
      sl(),
    ),
  );

  sl.registerLazySingleton<GetTopCustomersUseCase>(
    () => GetTopCustomersUseCase(
      reportsRepository: sl(),
    ),
  );

  sl.registerLazySingleton<GetBlockedPeriodsUseCase>(
    () => GetBlockedPeriodsUseCase(
      repository: sl(),
    ),
  );

  sl.registerLazySingleton<AddBlockedPeriodUseCase>(
    () => AddBlockedPeriodUseCase(
      repository: sl(),
    ),
  );

  sl.registerLazySingleton<GetFieldsUseCase>(
    () => GetFieldsUseCase(
      repository: sl(),
    ),
  );

  sl.registerLazySingleton<DeleteBlockedPeriodUseCase>(
    () => DeleteBlockedPeriodUseCase(
      repository: sl(),
    ),
  );
  
  sl.registerLazySingleton<GetBookedSlotsUseCase>(
    () => GetBookedSlotsUseCase(
      repository: sl(),
    ),
  );

  // Notifications Use Case
  sl.registerLazySingleton<SendAnnouncementUseCase>(
    () => SendAnnouncementUseCase(
      sl<NotificationRepository>(),
    ),
  );
  sl.registerLazySingleton<EmployeesUseCases>(
    () => EmployeesUseCases(repository: sl()
      
    ),
  );


  // ==================== BLoCs ====================

  sl.registerFactory<LoginBloc>(
    () => LoginBloc(
      loginUserCase: sl(),
    ),
  );

  sl.registerFactory<FieldBloc>(
    () => FieldBloc(
      getAllFildsUseCase: sl(),
      addFieldUseCase: sl(),
      updateFieldUseCase: sl(),
    ),
  );

  sl.registerFactory<AppConfigBloc>(
    () => AppConfigBloc(
      appConfigUserCase: sl(),
    ),
  );

  sl.registerFactory<BookingBloc>(
    () => BookingBloc(
      getBookingsUseCase: sl(),
      updateBookingsUseCase: sl(),
      searchBookingUseCase: sl(),
    ),
  );

  sl.registerFactory<BlockedPeriodBloc>(
    () => BlockedPeriodBloc(
      getBlockedPeriodsUseCase: sl(),
      getFieldsUseCase: sl(),
      addBlockedPeriodUseCase: sl(),
      deleteBlockedPeriodUseCase: sl(), getBookedSlotsUseCase: sl(),
    ),
  );

  sl.registerFactory<ReportsBloc>(
    () => ReportsBloc(
      getStatisticsOverview: sl(),
      getRevenueStatistics: sl(),
      getFieldStatistics: sl(),
      getBookingsReport: sl(),
      getTopCustomers: sl(),
    ),
  );

  sl.registerFactory<EmployeesBloc>(
    () => EmployeesBloc(
      useCases: sl<EmployeesUseCases>(),
    ),
  );

  sl.registerFactory<NotificationBloc>(
    () => NotificationBloc(
      sendAnnouncementUseCase: sl<SendAnnouncementUseCase>(),
    ),
  );
}
