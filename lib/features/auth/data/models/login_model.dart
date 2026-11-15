import 'package:adminplayzone/features/auth/domain/entities/login_entity.dart';

class LoginModel extends LoginEntity {
  LoginModel({required super.email, required super.password});
  factory LoginModel.fromJson(Map<String, dynamic> Json) {
    return LoginModel(email: Json['email'], password: Json['password']);
  }
   Map<String, dynamic> Tomap() {
    return {
      'email':email,
      'password':password
    };
  }
}
