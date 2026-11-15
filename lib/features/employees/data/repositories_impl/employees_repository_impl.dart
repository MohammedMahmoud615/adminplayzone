
import 'package:adminplayzone/features/employees/data/data_sources/employees_remote_data_source.dart';

import '../../domain/entities/employee_entity.dart';
import '../../domain/repositories/employees_repository.dart';
import '../models/employee_model.dart';

class EmployeesRepositoryImpl implements EmployeesRepository {
  final EmployeesRemoteDataSource remoteDataSource;

  EmployeesRepositoryImpl({required this.remoteDataSource});

  EmployeeModel _toModel(Map<String, dynamic> json) {
    return EmployeeModel.fromJson(json);
  }

  @override
  Future<List<EmployeeEntity>> getEmployees() async {
    final result = await remoteDataSource.getEmployees();
    return result.map(_toModel).toList();
  }

  @override
  Future<EmployeeEntity> createEmployee({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    final result = await remoteDataSource.createEmployee(
      email: email,
      password: password,
      fullName: fullName,
      phone: phone,
    );
  
    return _toModel(result);
  }

  @override
  Future<EmployeeEntity> updateEmployee({
    required String employeeId,
    required String fullName,
    required String phone,
  }) async {
    final result = await remoteDataSource.updateEmployee(
      employeeId: employeeId,
      fullName: fullName,
      phone: phone,
    );

    return _toModel(result);
  }

  @override
  Future<EmployeeEntity> setEmployeeActive({
    required String employeeId,
    required bool isActive,
  }) async {
    final result = await remoteDataSource.setEmployeeActive(
      employeeId: employeeId,
      isActive: isActive,
    );

    return _toModel(result);
  }
}
