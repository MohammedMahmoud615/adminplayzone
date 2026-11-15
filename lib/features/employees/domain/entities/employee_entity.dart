
import 'package:equatable/equatable.dart';

class EmployeeEntity extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String phone;
  final bool isActive;
  final DateTime? createdAt;

  const EmployeeEntity({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.isActive,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        phone,
        isActive,
        createdAt,
      ];
}
