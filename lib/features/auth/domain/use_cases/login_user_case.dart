import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/auth/domain/entities/login_entity.dart';
import 'package:adminplayzone/features/auth/domain/repositories/login_repository.dart';
import 'package:dartz/dartz.dart';

class LoginUserCase {
  final LoginRepository loginRepository;

  LoginUserCase({required this.loginRepository});
  Future<Either<Failuer, Unit>> call(LoginEntity loginEntity) async {
    return await loginRepository.login(loginEntity);
  }
}
