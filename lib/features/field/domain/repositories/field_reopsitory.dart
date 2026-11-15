import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';

abstract class FieldReopsitory {
  Future<Either<Failuer, List<FieldEntity>>> getAllFields();

  Future<Either<Failuer, Unit>> AddField(
    FieldEntity fieldEntity,
    XFile? image,
  );

  Future<Either<Failuer, Unit>> udpateField(
    FieldEntity fieldEntity,
    XFile? image,
  );
}
