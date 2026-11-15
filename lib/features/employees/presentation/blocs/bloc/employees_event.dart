
import 'package:equatable/equatable.dart';

abstract class EmployeesEvent extends Equatable {
  const EmployeesEvent();

  @override
  List<Object?> get props => [];
}

class LoadEmployeesEvent extends EmployeesEvent {
  const LoadEmployeesEvent();
}

class CreateEmployeeEvent extends EmployeesEvent {
  final String email;
  final String password;
  final String fullName;
  final String phone;

  const CreateEmployeeEvent({
    required this.email,
    required this.password,
    required this.fullName,
    required this.phone,
  });

  @override
  List<Object?> get props => [email, password, fullName, phone];
}

class UpdateEmployeeEvent extends EmployeesEvent {
  final String employeeId;
  final String fullName;
  final String phone;

  const UpdateEmployeeEvent({
    required this.employeeId,
    required this.fullName,
    required this.phone,
  });

  @override
  List<Object?> get props => [employeeId, fullName, phone];
}

class SetEmployeeActiveEvent extends EmployeesEvent {
  final String employeeId;
  final bool isActive;

  const SetEmployeeActiveEvent({
    required this.employeeId,
    required this.isActive,
  });

  @override
  List<Object?> get props => [employeeId, isActive];
}
