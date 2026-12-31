import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_metrics.dart';
import 'app_text.dart';

/// Builds the AquaPasar Material theme from design tokens.
abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.tealStart,
      brightness: Brightness.light,
      primary: AppColors.tealStart,
      onPrimary: AppColors.surface,
      secondary: AppColors.coralStart,
      onSecondary: AppColors.surface,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.errorText,
      onError: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: AppText.bodyFamily,
      textTheme: AppText.textTheme,
      scaffoldBackgroundColor: AppColors.pageBg,
      dividerColor: AppColors.borderSoft,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.tealEnd,
        foregroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: AppText.input.copyWith(color: AppColors.mutedInk),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppMetrics.radiusInput),
          borderSide: const BorderSide(color: AppColors.border, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppMetrics.radiusInput),
          borderSide: const BorderSide(color: AppColors.border, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppMetrics.radiusInput),
          borderSide: const BorderSide(color: AppColors.coralAccent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppMetrics.radiusInput),
          borderSide: const BorderSide(color: AppColors.errorText, width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppMetrics.radiusCard),
        ),
      ),
    );
  }
}
