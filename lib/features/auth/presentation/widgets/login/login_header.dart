import 'package:flutter/material.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key, });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
image: const DecorationImage(
  image: AssetImage('assets/images/images.png'),
  fit: BoxFit.cover,
),          
            shape: BoxShape.circle,
          ),
        
        ),

        const SizedBox(height: 28),

        // Title
        Text(
          'مرحباً بك',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'سجّل الدخول لإدارة ملاعبك وحجوزاتك',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.65),
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
