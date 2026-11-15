import 'package:adminplayzone/features/auth/domain/entities/login_entity.dart';
import 'package:adminplayzone/features/auth/presentation/blocs/login/login_bloc.dart';
import 'package:adminplayzone/injection_container.dart';
import 'package:adminplayzone/page_navigation_bar.dart';
import 'package:adminplayzone/widget/shwo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginFilledButton extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isFormValid;

  const LoginFilledButton({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.isFormValid,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginBloc>(),
      child: BlocConsumer<LoginBloc, LoginState>(
        listener: (context, state) {
          // فشل تسجيل الدخول
          if (state is LoginError) {
            Show.dialog(
              context: context,
              title: 'فشل تسجيل الدخول',
              content:
                  'البريد الإلكتروني أو كلمة المرور غير صحيحة. يرجى التحقق والمحاولة مرة أخرى.',
              icon: Icon(
                Icons.error,
                color: Theme.of(context).colorScheme.error,
              ),
            );
          }

          // لا يوجد إنترنت
          if (state is LoginNoInternet) {
            Show.dialog(
              context: context,
              title: 'لا يوجد اتصال بالإنترنت',
              content:
                  'يرجى التحقق من اتصال جهازك بالإنترنت ثم المحاولة مرة أخرى.',
              icon: Icon(
                Icons.wifi_off,
                color: Theme.of(context).colorScheme.error,
              ),
            );
          }

          // تسجيل الدخول نجح
          if (state is Loginloaded) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const PageNavigationBar(),
              ),
            );
          }
        },

        builder: (context, state) {
          final bool isLoading = state is LoginLoading;

          // الزر يتفعل فقط عندما تكون البيانات صحيحة
          final bool isButtonEnabled = isFormValid && !isLoading;

          return SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: !isButtonEnabled
                  ? null
                  : () {
                      final email = emailController.text.trim();
                      final password = passwordController.text;

                      context.read<LoginBloc>().add(
                            LoginSubmitted(
                              loginEntity: LoginEntity(
                                email: email,
                                password: password,
                              ),
                            ),
                          );
                    },

              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),

              child: isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      'تسجيل الدخول',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
