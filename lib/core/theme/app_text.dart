import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Design tokens for AquaPasar typography.
///
/// Headings and emphasised values use Baloo 2 (600/700).
/// Body text, labels, and controls use Nunito (600/700).
abstract final class AppText {
  static const String displayFamily = 'Baloo 2';
  static const String bodyFamily = 'Nunito';

  static const TextStyle h1 = TextStyle(
    fontFamily: displayFamily,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColors.ink,
  );

  static const TextStyle h1Compact = TextStyle(
    fontFamily: displayFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColors.ink,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: displayFamily,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.ink,
  );

  static const TextStyle displayValue = TextStyle(
    fontFamily: displayFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.ink,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: displayFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: AppColors.ink,
  );

  static const TextStyle bodyBold = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.ink,
  );

  static const TextStyle input = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.ink,
  );

  static const TextStyle button = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.ink,
  );

  static TextTheme get textTheme => const TextTheme(
    displaySmall: h1,
    headlineMedium: h1Compact,
    headlineSmall: displayValue,
    titleLarge: cardTitle,
    titleMedium: h2,
    titleSmall: bodyBold,
    bodyLarge: input,
    bodyMedium: body,
    labelLarge: button,
    labelMedium: bodyBold,
  );
}
