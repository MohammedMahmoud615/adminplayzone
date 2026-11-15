import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  // =========================================================
  // DARK THEME
  // =========================================================
  
  static ThemeData get darkTheme {
    
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.primary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.secondary,
      tertiary: AppColors.tertiary,
      onTertiary: AppColors.onTertiary,
      tertiaryContainer: AppColors.tertiaryContainer,
      onTertiaryContainer: AppColors.tertiary,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: AppColors.error,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surfaceElevated,
      surfaceContainerHigh: AppColors.surfaceInteractive,
      surfaceContainerHighest: AppColors.outline,
      outline: AppColors.outline,
      onSurfaceVariant: AppColors.textSecondary,
    );

    return _buildTheme(colorScheme, Brightness.dark);
  }

  // =========================================================
  // LIGHT THEME
  // =========================================================
  static ThemeData get lightTheme {
    
    const colorScheme = ColorScheme.light(
      brightness: Brightness.light,
      primary: AppColors.lightPrimary,
      onPrimary: AppColors.lightOnPrimary,
      primaryContainer: AppColors.lightPrimaryContainer,
      onPrimaryContainer: Color(0xFF005C32),
      secondary: AppColors.lightSecondary,
      onSecondary: AppColors.lightOnSecondary,
      secondaryContainer: AppColors.lightSecondaryContainer,
      onSecondaryContainer: Color(0xFF003744),
      tertiary: AppColors.lightTertiary,
      onTertiary: AppColors.lightOnTertiary,
      tertiaryContainer: AppColors.lightTertiaryContainer,
      onTertiaryContainer: Color(0xFF4A2B00),
      error: AppColors.lightError,
      onError: AppColors.lightOnError,
      errorContainer: AppColors.lightErrorContainer,
      onErrorContainer: Color(0xFF5F1110),
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightTextPrimary,
      surfaceContainerLowest: AppColors.lightBackground,
      surfaceContainerLow: AppColors.lightSurface,
      surfaceContainer: AppColors.lightSurfaceElevated,
      surfaceContainerHigh: AppColors.lightSurfaceInteractive,
      surfaceContainerHighest: AppColors.lightOutline,
      outline: AppColors.lightOutline,
      onSurfaceVariant: AppColors.lightTextSecondary,
    );

    return _buildTheme(colorScheme, Brightness.light);
  }

  // =========================================================
  // CORE THEME BUILDER (DRY Principle)
  // =========================================================
  static ThemeData _buildTheme(ColorScheme colorScheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    
    final backgroundColor = isDark ? AppColors.background : AppColors.lightBackground;
    final surfaceColor = isDark ? AppColors.surface : AppColors.lightSurface;
    final outlineColor = isDark ? AppColors.outline : AppColors.lightOutline;
    final primaryColor = isDark ? AppColors.primary : AppColors.lightPrimary;
    final secondaryColor = isDark ? AppColors.secondary : AppColors.lightSecondary;
    final textPrimaryColor = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final textSecondaryColor = isDark ? AppColors.textSecondary : AppColors.lightTextSecondary;
    final textMutedColor = isDark ? AppColors.textMuted : AppColors.lightTextMuted;
    final surfaceInteractiveColor = isDark ? AppColors.surfaceInteractive : AppColors.lightSurfaceInteractive;
    final surfaceElevatedColor = isDark ? AppColors.surfaceElevated : AppColors.lightSurfaceElevated;
    final primaryContainerColor = isDark ? AppColors.primaryContainer : AppColors.lightPrimaryContainer;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Cairo',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundColor,
      textTheme: AppTextStyles.textTheme(colorScheme),

      // App Bar
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        foregroundColor: textPrimaryColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),

      // Card
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: outlineColor, width: 1),
        ),
      ),

      // Elevated Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: isDark ? AppColors.onPrimary : AppColors.lightOnPrimary,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),

      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: secondaryColor,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: secondaryColor),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: outlineColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: outlineColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: primaryColor, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? AppColors.error : AppColors.lightError)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: isDark ? AppColors.error : AppColors.lightError, width: 1.5)),
        hintStyle: TextStyle(color: textMutedColor),
        labelStyle: TextStyle(color: textSecondaryColor),
        floatingLabelStyle: TextStyle(color: primaryColor, fontWeight: FontWeight.w600),
        prefixIconColor: textSecondaryColor,
        suffixIconColor: textSecondaryColor,
      ),

      // Navigation Bar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        elevation: 0,
        height: 70,
        indicatorColor: primaryContainerColor,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: primaryColor);
          }
          return IconThemeData(color: textMutedColor);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(color: primaryColor, fontWeight: FontWeight.w600, fontSize: 12);
          }
          return TextStyle(color: textMutedColor, fontSize: 12);
        }),
      ),

      // Divider & Icon
      dividerTheme: DividerThemeData(color: outlineColor, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: textSecondaryColor),

      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: surfaceElevatedColor,
        selectedColor: primaryContainerColor,
        side: BorderSide(color: outlineColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: TextStyle(color: textPrimaryColor, fontSize: 13, fontWeight: FontWeight.w500),
        secondaryLabelStyle: TextStyle(color: primaryColor, fontSize: 13, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),

      // Checkbox
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return surfaceInteractiveColor;
        }),
        checkColor: WidgetStateProperty.all(isDark ? AppColors.onPrimary : AppColors.lightOnPrimary),
        side: BorderSide(color: outlineColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return textMutedColor;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return primaryContainerColor;
          return surfaceInteractiveColor;
        }),
        trackOutlineColor: WidgetStateProperty.all(outlineColor),
      ),

      // Progress Indicator
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: surfaceInteractiveColor,
        circularTrackColor: surfaceInteractiveColor,
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: isDark ? AppColors.onPrimary : AppColors.lightOnPrimary,
        elevation: 0,
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: outlineColor),
        ),
        titleTextStyle: TextStyle(color: textPrimaryColor, fontSize: 20, fontWeight: FontWeight.w700),
        contentTextStyle: TextStyle(color: textSecondaryColor, fontSize: 14, height: 1.5),
      ),

      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceColor,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: textMutedColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}