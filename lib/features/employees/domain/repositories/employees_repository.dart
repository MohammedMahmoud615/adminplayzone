
import '../entities/employee_entity.dart';

abstract class EmployeesRepository {
  Future<List<EmployeeEntity>> getEmployees();

  Future<EmployeeEntity> createEmployee({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  });

  Future<EmployeeEntity> updateEmployee({
    required String employeeId,
    required String fullName,
    required String phone,
  });

  Future<EmployeeEntity> setEmployeeActive({
    required String employeeId,
    required bool isActive,
  });
}
