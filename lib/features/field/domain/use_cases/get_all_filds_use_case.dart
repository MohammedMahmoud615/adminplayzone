import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';
import 'package:adminplayzone/features/field/domain/repositories/field_reopsitory.dart';
import 'package:dartz/dartz.dart';

class GetAllFildsUseCase {
  final FieldReopsitory fieldReopsitory;

  GetAllFildsUseCase({required this.fieldReopsitory});
  Future<Either<Failuer, List<FieldEntity>>> call() async {
    return await fieldReopsitory.getAllFields();
  }
}
