
import 'package:flutter/foundation.dart';
import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/field/data/data_sources/field_data_sourse.dart';
import 'package:adminplayzone/features/field/data/models/field_model.dart';
import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';
import 'package:adminplayzone/features/field/domain/repositories/field_reopsitory.dart';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';

class FieldReopsitoryImpl extends FieldReopsitory {
  final FieldDataSourse fieldDataSourse;

  FieldReopsitoryImpl({
    required this.fieldDataSourse,
  });

  @override
  Future<Either<Failuer, Unit>> AddField(
    FieldEntity fieldEntity,
    XFile? image,
  ) async {
    try {
      final result = await fieldDataSourse.addField(
        FieldModel(
          name: fieldEntity.name,
          pricePerHour: fieldEntity.pricePerHour,
          openingTime: fieldEntity.openingTime,
          closingTime: fieldEntity.closingTime,
          workingDays: fieldEntity.workingDays,
          imageUrl: fieldEntity.imageUrl,
        ),
        image,
      );

      return Right(result);
    } catch (e, stackTrace) {
      debugPrint('AddField Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failuer, List<FieldEntity>>> getAllFields() async {
    try {
      final result = await fieldDataSourse.getAllFields();

      return Right(result);
    } catch (e, stackTrace) {
      debugPrint('GetAllFields Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failuer, Unit>> udpateField(
    FieldEntity fieldEntity,
    XFile? image,
  ) async {
    try {
      final result = await fieldDataSourse.updateField(
        FieldModel(
          id: fieldEntity.id,
          name: fieldEntity.name,
          pricePerHour: fieldEntity.pricePerHour,
          openingTime: fieldEntity.openingTime,
          closingTime: fieldEntity.closingTime,
          workingDays: fieldEntity.workingDays,
          imageUrl: fieldEntity.imageUrl,
          isActive: fieldEntity.isActive,
        ),
        image,
      );

      return Right(result);
    } catch (e, stackTrace) {
      debugPrint('UpdateField Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      return Left(ServerFailure(e.toString()));
    }
  }
}
