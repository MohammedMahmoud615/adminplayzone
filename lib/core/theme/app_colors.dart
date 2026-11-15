import 'package:flutter/material.dart';

abstract final class AppColors {
  // =========================================================
  // DARK THEME PALETTE
  // =========================================================
  static const background = Color(0xFF0A1128);
  static const surface = Color(0xFF101935);
  static const surfaceElevated = Color(0xFF162044);
  static const surfaceInteractive = Color(0xFF1E2A4A);
  static const outline = Color(0xFF27375E);

  // Primary - Soft Electric Green
  static const primary = Color(0xFF00D66F);
  static const onPrimary = Color(0xFF041A0D);
  static const primaryContainer = Color(0x1F00D66F);

  // Secondary - Calm Cyan
  static const secondary = Color(0xFF00BFE8);
  static const onSecondary = Color(0xFF001A22);
  static const secondaryContainer = Color(0x1F00BFE8);

  // Tertiary - Warm Amber
  static const tertiary = Color(0xFFF2A51A);
  static const onTertiary = Color(0xFF241500);
  static const tertiaryContainer = Color(0x1FF2A51A);

  // Error
  static const error = Color(0xFFE5484D);
  static const onError = Colors.white;
  static const errorContainer = Color(0x1FE5484D);

  // Text
  static const textPrimary = Color(0xFFF8FAFC);
  static const textSecondary = Color(0xFFB7C3D4);
  static const textMuted = Color(0xFF7F8DA3);

  // =========================================================
  // LIGHT THEME PALETTE
  // =========================================================
  static const lightBackground = Color(0xFFF5F7FB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceElevated = Color(0xFFF0F4F8);
  static const lightSurfaceInteractive = Color(0xFFE7EDF4);
  static const lightOutline = Color(0xFFD6DEE9);

  // Primary
  static const lightPrimary = Color(0xFF009B56);
  static const lightOnPrimary = Colors.white;
  static const lightPrimaryContainer = Color(0xFFD8F6E7);

  // Secondary
  static const lightSecondary = Color(0xFF008EAE);
  static const lightOnSecondary = Colors.white;
  static const lightSecondaryContainer = Color(0xFFD5F3F9);

  // Tertiary
  static const lightTertiary = Color(0xFFCC7F00);
  static const lightOnTertiary = Colors.white;
  static const lightTertiaryContainer = Color(0xFFFFE9BE);

  // Error
  static const lightError = Color(0xFFD92D20);
  static const lightOnError = Colors.white;
  static const lightErrorContainer = Color(0xFFFEE4E2);

  // Text
  static const lightTextPrimary = Color(0xFF172033);
  static const lightTextSecondary = Color(0xFF4B5870);
  static const lightTextMuted = Color(0xFF6F7C91);

  // =========================================================
  // COMMON
  // =========================================================
  static const white = Colors.white;
  static const black = Colors.black;
  static const transparent = Colors.transparent;
}