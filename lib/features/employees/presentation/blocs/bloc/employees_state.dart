
import 'package:adminplayzone/features/employees/domain/entities/employee_entity.dart';
import 'package:equatable/equatable.dart';

enum EmployeesStatus {
  initial,
  loading,
  success,
  actionSuccess,
  failure,
}

class EmployeesState extends Equatable {
  final EmployeesStatus status;
  final List<EmployeeEntity> employees;
  final String? message;

  const EmployeesState({
    this.status = EmployeesStatus.initial,
    this.employees = const [],
    this.message,
  });

  EmployeesState copyWith({
    EmployeesStatus? status,
    List<EmployeeEntity>? employees,
    String? message,
    bool clearMessage = false,
  }) {
    return EmployeesState(
      status: status ?? this.status,
      employees: employees ?? this.employees,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, employees, message];
}
