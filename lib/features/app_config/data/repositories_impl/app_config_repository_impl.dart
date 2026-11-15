import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/app_config/data/data_sources/app_config_data_source.dart';
import 'package:adminplayzone/features/app_config/domain/entities/app_config_entity.dart';
import 'package:adminplayzone/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:dartz/dartz.dart';

class AppConfigRepositoryImpl implements AppConfigRepository {
  final AppConfigDataSource appConfigDataSource;

  AppConfigRepositoryImpl({
    required this.appConfigDataSource,
  });

  @override
  Future<Either<Failuer, AppConfigEntity>> getAppConfig() async {
    try {
      final result = await appConfigDataSource.getAppConfig();

      return Right(result);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }
}