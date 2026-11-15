import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';
import 'package:adminplayzone/features/field/domain/repositories/field_reopsitory.dart';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';

class AddFieldUseCase {
  final FieldReopsitory fieldReopsitory;

  AddFieldUseCase({required this.fieldReopsitory});
  Future<Either<Failuer, Unit>> call(FieldEntity fieldEntity,   XFile? image,
) async {
    return await fieldReopsitory.AddField(fieldEntity, image);
  }
}
