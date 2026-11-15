import 'package:adminplayzone/features/auth/presentation/widgets/login/login_filled_button.dart';
import 'package:adminplayzone/features/auth/presentation/widgets/login/login_header.dart';
import 'package:adminplayzone/features/auth/presentation/widgets/login/login_text_field.dart';
import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;

  bool _isFormValid = false;

  // التحقق من صيغة البريد الإلكتروني
  bool _isValidEmail(String email) {
    return RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email);
  }

  // التحقق من البريد وكلمة المرور أثناء الكتابة
  void _validateFields() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    String? emailError;
    String? passwordError;

    // التحقق من البريد
    if (email.isNotEmpty) {
      if (!_isValidEmail(email)) {
        emailError = 'صيغة البريد الإلكتروني غير صحيحة';
      }
    }

    // التحقق من كلمة المرور
    if (password.isNotEmpty && password.length < 6) {
      passwordError = 'كلمة المرور يجب ألا تقل عن 6 أحرف';
    }

    // هل جميع البيانات صحيحة؟
    final isValid = email.isNotEmpty &&
        _isValidEmail(email) &&
        password.length >= 6;

    // تحديث الواجهة عند تغير الأخطاء أو صلاحية البيانات
    if (_emailError != emailError ||
        _passwordError != passwordError ||
        _isFormValid != isValid) {
      setState(() {
        _emailError = emailError;
        _passwordError = passwordError;
        _isFormValid = isValid;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    // مراقبة الكتابة في الحقلين
    _emailController.addListener(_validateFields);
    _passwordController.addListener(_validateFields);
  }

  @override
  void dispose() {
    _emailController.removeListener(_validateFields);
    _passwordController.removeListener(_validateFields);

    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  Widget _animatedItem({
    required Widget child,
    required Duration delay,
  }) {
    return PlayAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      delay: delay,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 32,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(
                  children: [
                    // Header
                    _animatedItem(
                      delay: const Duration(milliseconds: 0),
                      child: const LoginHeader(),
                    ),

                    const SizedBox(height: 40),

                    // Email
                    _animatedItem(
                      delay: const Duration(milliseconds: 150),
                      child: LoginTextField(
                        controller: _emailController,
                        labelText: 'البريد الإلكتروني',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        errorText: _emailError,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Password
                    _animatedItem(
                      delay: const Duration(milliseconds: 300),
                      child: LoginTextField(
                        controller: _passwordController,
                        labelText: 'كلمة المرور',
                        prefixIcon: Icons.lock_outline,
                        isPassword: true,
                        errorText: _passwordError,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Login button
                    _animatedItem(
                      delay: const Duration(milliseconds: 450),
                      child: LoginFilledButton(
                        emailController: _emailController,
                        passwordController: _passwordController,
                        isFormValid: _isFormValid,
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
