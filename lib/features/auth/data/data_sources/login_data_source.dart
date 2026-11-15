
import 'package:adminplayzone/features/auth/data/models/login_model.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class LoginDataSource {
  Future<Unit> login(LoginModel loginModel);
}

class LoginDataSourceImpl implements LoginDataSource {
  final SupabaseClient supabase;

  LoginDataSourceImpl({
    required this.supabase,
  });

  @override
  Future<Unit> login(LoginModel loginModel) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: loginModel.email.trim(),
        password: loginModel.password,
      );

      final user = response.user;

      if (user == null) {
        throw Exception('فشل تسجيل الدخول');
      }

      // جلب الصلاحيات من Supabase Auth
      final appMetadata = user.appMetadata;

      final role = appMetadata['role'] as String?;
      final isActive = appMetadata['is_active'] == true;

      // التحقق من الدور
      if (role != 'owner' && role != 'booking_staff') {
        await supabase.auth.signOut();
        throw Exception(
          'هذا الحساب غير مسموح له بالدخول إلى تطبيق الإدارة',
        );
      }

      // التحقق من حالة الحساب
      if (!isActive) {
        await supabase.auth.signOut();
        throw Exception(
          'هذا الحساب معطّل، يرجى التواصل مع صاحب الملعب',
        );
      }

      return unit;
    } on AuthException {
      rethrow;
    }
  }
}
