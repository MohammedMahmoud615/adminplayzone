import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/auth/domain/entities/login_entity.dart';
import 'package:dartz/dartz.dart';

abstract class LoginRepository {
Future<Either<Failuer, Unit>> login(LoginEntity loginEntity);
}
