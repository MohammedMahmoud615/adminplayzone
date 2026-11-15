part of 'field_bloc.dart';

sealed class FieldEvent extends Equatable {
  const FieldEvent();

  @override
  List<Object?> get props => [];
}

// جلب جميع الملاعب
final class GetAllFieldsEvent extends FieldEvent {}

// إضافة ملعب
final class AddFieldEvent extends FieldEvent {
  final FieldEntity field;
  final XFile? image;

  const AddFieldEvent({
    required this.field,
    this.image,
  });

  @override
  List<Object?> get props => [
        field,
        image?.path,
      ];
}

// تعديل ملعب
final class UpdateFieldEvent extends FieldEvent {
  final FieldEntity field;
  final XFile? image;

  const UpdateFieldEvent({
    required this.field,
    this.image,
  });

  @override
  List<Object?> get props => [
        field,
        image?.path,
      ];
}
