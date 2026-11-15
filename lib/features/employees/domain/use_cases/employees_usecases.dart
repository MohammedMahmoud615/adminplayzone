import '../entities/employee_entity.dart';
import '../repositories/employees_repository.dart';

class EmployeesUseCases {
  final EmployeesRepository repository;

  EmployeesUseCases({required this.repository});

  Future<List<EmployeeEntity>> getEmployees() {
    return repository.getEmployees();
  }

  Future<EmployeeEntity> createEmployee({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) {
    return repository.createEmployee(
      email: email,
      password: password,
      fullName: fullName,
      phone: phone,
    );
  }

  Future<EmployeeEntity> updateEmployee({
    required String employeeId,
    required String fullName,
    required String phone,
  }) {
    return repository.updateEmployee(
      employeeId: employeeId,
      fullName: fullName,
      phone: phone,
    );
  }

  Future<EmployeeEntity> setEmployeeActive({
    required String employeeId,
    required bool isActive,
  }) {
    return repository.setEmployeeActive(
      employeeId: employeeId,
      isActive: isActive,
    );
  }
}
