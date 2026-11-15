
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class EmployeesRemoteDataSource {
  Future<List<Map<String, dynamic>>> getEmployees();

  Future<Map<String, dynamic>> createEmployee({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  });

  Future<Map<String, dynamic>> updateEmployee({
    required String employeeId,
    required String fullName,
    required String phone,
  });

  Future<Map<String, dynamic>> setEmployeeActive({
    required String employeeId,
    required bool isActive,
  });
}

class EmployeesRemoteDataSourceImpl
    implements EmployeesRemoteDataSource {
  final SupabaseClient supabase;

  EmployeesRemoteDataSourceImpl({required this.supabase});

  Future<Map<String, dynamic>> _invoke(
    Map<String, dynamic> body,
  ) async {
    final response = await supabase.functions.invoke(
      'manage-employees',
      body: body,
    );

    final data = response.data;

    if (response.status < 200 || response.status >= 300) {
      if (data is Map && data['error'] != null) {
        throw Exception(data['error'].toString());
      }

      throw Exception('فشل تنفيذ العملية');
    }

    if (data is! Map) {
      throw Exception('استجابة غير صحيحة من الخادم');
    }

    if (data['error'] != null) {
      throw Exception(data['error'].toString());
    }

    return Map<String, dynamic>.from(data);
  }

  @override
  Future<List<Map<String, dynamic>>> getEmployees() async {
    final data = await _invoke({'action': 'list'});
    final employees = data['employees'];

    if (employees is! List) {
      throw Exception('تعذر قراءة قائمة الموظفين');
    }

    return employees
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  @override
  Future<Map<String, dynamic>> createEmployee({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    final data = await _invoke({
      'action': 'create',
      'email': email.trim(),
      'password': password,
      'full_name': fullName.trim(),
      'phone': phone.trim(),
    });

    final employee = data['employee'];

    if (employee is! Map) {
      throw Exception('لم يتم إرجاع بيانات الموظف');
    }

    return Map<String, dynamic>.from(employee);
  }

  @override
  Future<Map<String, dynamic>> updateEmployee({
    required String employeeId,
    required String fullName,
    required String phone,
  }) async {
    final data = await _invoke({
      'action': 'update',
      'employee_id': employeeId,
      'full_name': fullName.trim(),
      'phone': phone.trim(),
    });

    final employee = data['employee'];

    if (employee is! Map) {
      throw Exception('تعذر تحديث بيانات الموظف');
    }

    return Map<String, dynamic>.from(employee);
  }

  @override
  Future<Map<String, dynamic>> setEmployeeActive({
    required String employeeId,
    required bool isActive,
  }) async {
    final data = await _invoke({
      'action': 'set_active',
      'employee_id': employeeId,
      'is_active': isActive,
    });

    final employee = data['employee'];

    if (employee is! Map) {
      throw Exception('تعذر تغيير حالة الموظف');
    }

    return Map<String, dynamic>.from(employee);
  }
}
