
import 'package:adminplayzone/features/employees/domain/use_cases/employees_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'employees_event.dart';
import 'employees_state.dart';

class EmployeesBloc extends Bloc<EmployeesEvent, EmployeesState> {
  final EmployeesUseCases useCases;

  EmployeesBloc({required this.useCases})
      : super(const EmployeesState()) {
    on<LoadEmployeesEvent>(_onLoad);
    on<CreateEmployeeEvent>(_onCreate);
    on<UpdateEmployeeEvent>(_onUpdate);
    on<SetEmployeeActiveEvent>(_onSetActive);
  }

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _onLoad(
    LoadEmployeesEvent event,
    Emitter<EmployeesState> emit,
  ) async {
    emit(state.copyWith(
      status: EmployeesStatus.loading,
      clearMessage: true,
    ));

    try {
      final employees = await useCases.getEmployees();

      emit(state.copyWith(
        status: EmployeesStatus.success,
        employees: employees,
        clearMessage: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: EmployeesStatus.failure,
        message: _errorMessage(error),
      ));
    }
  }

  Future<void> _onCreate(
    CreateEmployeeEvent event,
    Emitter<EmployeesState> emit,
  ) async {
    emit(state.copyWith(
      status: EmployeesStatus.loading,
      clearMessage: true,
    ));

    try {
      await useCases.createEmployee(
        email: event.email,
        password: event.password,
        fullName: event.fullName,
        phone: event.phone,
      );

      final employees = await useCases.getEmployees();

      emit(state.copyWith(
        status: EmployeesStatus.actionSuccess,
        employees: employees,
        message: 'تمت إضافة الموظف بنجاح',
      ));
    } catch (error) {
      emit(state.copyWith(
        status: EmployeesStatus.failure,
        message: _errorMessage(error),
      ));
    }
  }

  Future<void> _onUpdate(
    UpdateEmployeeEvent event,
    Emitter<EmployeesState> emit,
  ) async {
    emit(state.copyWith(
      status: EmployeesStatus.loading,
      clearMessage: true,
    ));

    try {
      await useCases.updateEmployee(
        employeeId: event.employeeId,
        fullName: event.fullName,
        phone: event.phone,
      );

      final employees = await useCases.getEmployees();

      emit(state.copyWith(
        status: EmployeesStatus.actionSuccess,
        employees: employees,
        message: 'تم تعديل بيانات الموظف بنجاح',
      ));
    } catch (error) {
      emit(state.copyWith(
        status: EmployeesStatus.failure,
        message: _errorMessage(error),
      ));
    }
  }

  Future<void> _onSetActive(
    SetEmployeeActiveEvent event,
    Emitter<EmployeesState> emit,
  ) async {
    emit(state.copyWith(
      status: EmployeesStatus.loading,
      clearMessage: true,
    ));

    try {
      await useCases.setEmployeeActive(
        employeeId: event.employeeId,
        isActive: event.isActive,
      );

      final employees = await useCases.getEmployees();

      emit(state.copyWith(
        status: EmployeesStatus.actionSuccess,
        employees: employees,
        message: event.isActive
            ? 'تم تفعيل الموظف'
            : 'تم إيقاف الموظف',
      ));
    } catch (error) {
      emit(state.copyWith(
        status: EmployeesStatus.failure,
        message: _errorMessage(error),
      ));
    }
  }
}
