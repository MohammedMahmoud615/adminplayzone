import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/app_config/domain/entities/app_config_entity.dart';
import 'package:adminplayzone/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:dartz/dartz.dart';

class AppConfigUserCase {
  final AppConfigRepository appConfigRepository;

  AppConfigUserCase({required this.appConfigRepository});
  Future<Either<Failuer, AppConfigEntity>> call() async {
    return await appConfigRepository.getAppConfig();
  }
}
