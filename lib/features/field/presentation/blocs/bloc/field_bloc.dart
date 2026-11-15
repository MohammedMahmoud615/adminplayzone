import 'package:adminplayzone/features/field/domain/entities/field_entity.dart';
import 'package:adminplayzone/features/field/domain/use_cases/add_field_use_case.dart';
import 'package:adminplayzone/features/field/domain/use_cases/get_all_filds_use_case.dart';
import 'package:adminplayzone/features/field/domain/use_cases/update_field_use_case.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

part 'field_event.dart';
part 'field_state.dart';

class FieldBloc extends Bloc<FieldEvent, FieldState> {
  final GetAllFildsUseCase getAllFildsUseCase;
  final AddFieldUseCase addFieldUseCase;
  final UpdateFieldUseCase updateFieldUseCase;

  FieldBloc({
    required this.getAllFildsUseCase,
    required this.addFieldUseCase,
    required this.updateFieldUseCase,
  }) : super(FieldInitial()) {
    on<GetAllFieldsEvent>(_onGetAllFields);
    on<AddFieldEvent>(_onAddField);
    on<UpdateFieldEvent>(_onUpdateField);
  }

  Future<void> _onGetAllFields(
    GetAllFieldsEvent event,
    Emitter<FieldState> emit,
  ) async {
    emit(FieldLoading());

    final result = await getAllFildsUseCase();

    result.fold(
      (failure) {
        emit(FieldError(message: failure.toString()));
      },
      (fields) {
        emit(FieldLoaded(fields: fields));
      },
    );
  }

  Future<void> _onAddField(
    AddFieldEvent event,
    Emitter<FieldState> emit,
  ) async {
    emit(FieldLoading());

    final result = await addFieldUseCase(event.field, event.image);

    await result.fold(
      (failure) async {
        emit(FieldError(message: failure.toString()));
      },
      (_) async {
        final fieldsResult = await getAllFildsUseCase();

        fieldsResult.fold(
          (failure) {
            emit(FieldError(message: failure.toString()));
          },
          (fields) {
            emit(FieldLoaded(fields: fields));
          },
        );
      },
    );
  }

  Future<void> _onUpdateField(
    UpdateFieldEvent event,
    Emitter<FieldState> emit,
  ) async {
    emit(FieldLoading());

    final result = await updateFieldUseCase(event.field, event.image);

    await result.fold(
      (failure) async {
        emit(FieldError(message: failure.toString()));
      },
      (_) async {
        final fieldsResult = await getAllFildsUseCase();

        fieldsResult.fold(
          (failure) {
            emit(FieldError(message: failure.toString()));
          },
          (fields) {
            emit(FieldLoaded(fields: fields));
          },
        );
      },
    );
  }
}
