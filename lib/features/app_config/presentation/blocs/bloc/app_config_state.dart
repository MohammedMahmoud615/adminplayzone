import 'package:adminplayzone/features/app_config/domain/entities/app_config_entity.dart';

abstract class AppConfigState {
  const AppConfigState();
}

class AppConfigInitial extends AppConfigState {
  const AppConfigInitial();
}

class AppConfigLoading extends AppConfigState {
  const AppConfigLoading();
}

class AppConfigLoaded extends AppConfigState {
  final AppConfigEntity appConfig;

  const AppConfigLoaded(this.appConfig);
}

class AppConfigError extends AppConfigState {
  final String message;

  const AppConfigError(this.message);
}