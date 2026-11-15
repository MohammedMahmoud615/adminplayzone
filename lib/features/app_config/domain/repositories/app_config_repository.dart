import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/app_config/domain/entities/app_config_entity.dart';
import 'package:dartz/dartz.dart';

abstract class AppConfigRepository {
  Future<Either<Failuer, AppConfigEntity>> getAppConfig();
}