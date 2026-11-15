import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/core/network/network_info.dart';

import 'package:adminplayzone/features/auth/data/data_sources/login_data_source.dart';
import 'package:adminplayzone/features/auth/data/models/login_model.dart';
import 'package:adminplayzone/features/auth/domain/entities/login_entity.dart';
import 'package:adminplayzone/features/auth/domain/repositories/login_repository.dart';

import 'package:dartz/dartz.dart';

class LoginRepositoryImpl extends LoginRepository {
  final LoginDataSource loginDataSource;
  final NetworkInfo networkInfo;

  LoginRepositoryImpl({
    required this.loginDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failuer, Unit>> login(LoginEntity loginEntity) async {
    // فحص الإنترنت أولاً
    if (!await networkInfo.isConnected) {
      return Left(
        NoInternetFailure('لا يوجد اتصال بالإنترنت'),
      );
    }

    try {
      final loginModel = LoginModel(
        email: loginEntity.email,
        password: loginEntity.password,
      );

      final result = await loginDataSource.login(loginModel);

      return Right(result);
    } catch (e) {
      print(e.toString());

      return Left(
        ServerFailure(e.toString()),
      );
    }
  }
}