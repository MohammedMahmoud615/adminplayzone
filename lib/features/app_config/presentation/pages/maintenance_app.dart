import 'package:adminplayzone/core/theme/app_colors.dart';
import 'package:adminplayzone/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class MaintenanceApp extends StatelessWidget {
  final String message;

  const MaintenanceApp({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Football Booking',
      theme: AppTheme.darkTheme,
      home: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Icon(
                      Icons.build_circle_outlined,
                      size: 55,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'التطبيق متوقف مؤقتًا',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.7,
                      color: Colors.white.withValues(alpha: 0.70),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'يرجى المحاولة مرة أخرى لاحقًا',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.50),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}