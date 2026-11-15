import 'package:adminplayzone/features/app_config/domain/use_cases/app_config_user_case.dart';
import 'package:adminplayzone/features/app_config/presentation/blocs/bloc/app_config_event.dart';
import 'package:adminplayzone/features/app_config/presentation/blocs/bloc/app_config_state.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class AppConfigBloc extends Bloc<AppConfigEvent, AppConfigState> {
  final AppConfigUserCase appConfigUserCase;

  AppConfigBloc({
    required this.appConfigUserCase,
  }) : super(const AppConfigInitial()) {
    on<GetAppConfigEvent>(_getAppConfig);
  }

  Future<void> _getAppConfig(
    GetAppConfigEvent event,
    Emitter<AppConfigState> emit,
  ) async {
    emit(const AppConfigLoading());

    final result = await appConfigUserCase();

    result.fold(
      (failure) {
        emit(AppConfigError(failure.message));
      },
      (appConfig) {
        emit(AppConfigLoaded(appConfig));
      },
    );
  }
}