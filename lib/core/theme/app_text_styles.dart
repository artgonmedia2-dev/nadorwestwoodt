import 'package:flutter/material.dart';
import 'package:nador_mobile/core/theme/app_colors.dart';

class AppTextStyles {
  // We recommend using google_fonts package in pubspec: `google_fonts: ^6.1.0`
  // and importing it, but here we define the raw style to be flexible.
  // 'Outfit' or 'Montserrat' fits the Nador Westwood vibe.
  static const String fontFamily = 'Montserrat';

  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.bold,
    height: 1.2,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    height: 1.3,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  // Helper getters for specific colors
  static TextStyle light(TextStyle base) => base.copyWith(color: AppColors.textPrimaryLight);
  static TextStyle dark(TextStyle base) => base.copyWith(color: AppColors.textPrimaryDark);
  static TextStyle mutedLight(TextStyle base) => base.copyWith(color: AppColors.textMutedLight);
  static TextStyle mutedDark(TextStyle base) => base.copyWith(color: AppColors.textMutedDark);
}
