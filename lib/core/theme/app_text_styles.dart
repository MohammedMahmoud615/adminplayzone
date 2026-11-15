import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static TextTheme textTheme(ColorScheme colors) {
    return TextTheme(
      displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.20, letterSpacing: -0.4, color: colors.onSurface),
      displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.20, letterSpacing: -0.3, color: colors.onSurface),
      displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.25, letterSpacing: -0.2, color: colors.onSurface),

      headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.25, color: colors.onSurface),
      headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.30, color: colors.onSurface),
      headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.30, color: colors.onSurface),

      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.30, color: colors.onSurface),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.35, color: colors.onSurface),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.35, color: colors.onSurface),

      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.55, color: colors.onSurface),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.50, color: colors.onSurfaceVariant),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.45, color: colors.onSurfaceVariant),

      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.30, color: colors.onSurface),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.30, color: colors.onSurfaceVariant),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, height: 1.30, color: colors.onSurfaceVariant),
    );
  }
}