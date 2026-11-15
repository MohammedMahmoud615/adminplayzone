import 'package:flutter/material.dart';

class LoginTextField extends StatefulWidget {
  final TextEditingController controller;
  final bool isPassword;
  final String labelText;
  final IconData prefixIcon;
  final TextInputType? keyboardType;
  final String? errorText;

  const LoginTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    this.isPassword = false,
    this.keyboardType,
    this.errorText,
  });

  @override
  State<LoginTextField> createState() => _LoginTextFieldState();
}

class _LoginTextFieldState extends State<LoginTextField> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,

      // إخفاء كلمة المرور
      obscureText: widget.isPassword ? _obscurePassword : false,

      keyboardType: widget.keyboardType,

      autofillHints: widget.isPassword
          ? const [AutofillHints.password]
          : const [AutofillHints.email],

      textDirection: TextDirection.ltr,

      textInputAction: widget.isPassword
          ? TextInputAction.done
          : TextInputAction.next,

      onSubmitted: widget.isPassword
          ? (_) => FocusScope.of(context).unfocus()
          : null,

      decoration: InputDecoration(
        labelText: widget.labelText,

        prefixIcon: Icon(widget.prefixIcon),

        // رسالة الخطأ
        errorText: widget.errorText,

        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
