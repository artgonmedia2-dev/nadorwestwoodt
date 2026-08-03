import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Nador West Wood — Complete Typography System
///
/// Font Pairing:
///   Display/Heading: Plus Jakarta Sans — geometric, premium, modern
///   Body/UI:         Inter — maximized readability on mobile screens
///
/// Why these fonts:
///   Plus Jakarta Sans matches the website's existing font choice and brings
///   a refined, industrial-chic personality — geometric letterforms with warm
///   curves. Perfect for a premium Moroccan wood brand.
///   Inter is the gold standard for UI readability, with carefully tuned
///   vertical metrics and open apertures for small text on mobile.
///
/// Arabic/RTL Strategy:
///   Use the system default Arabic font (Noto Sans Arabic on Android,
///   SF Arabic on iOS) via fontFamilyFallback. All layout uses
///   directional-aware properties (start/end, not left/right).

class AppTypography {
  AppTypography._();

  static const String displayFont = 'Plus Jakarta Sans';
  static const String bodyFont = 'Inter';

  /// Fallback fonts for Arabic/Darija support
  static const List<String> arabicFallback = [
    'Noto Sans Arabic',
    'SF Arabic',
    'Arial',
  ];

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // DISPLAY STYLES — Hero banners, splash, onboarding
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const TextStyle displayLarge = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 57,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.25,
    height: 1.12,
    color: AppColors.textPrimary,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.16,
    color: AppColors.textPrimary,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 36,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.22,
    color: AppColors.textPrimary,
  );

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // HEADLINE STYLES — Section headers, page titles
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.29,
    color: AppColors.textPrimary,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.33,
    color: AppColors.textPrimary,
  );

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // TITLE STYLES — Card titles, list items, app bars
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const TextStyle titleLarge = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.27,
    color: AppColors.textPrimary,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.43,
    color: AppColors.textPrimary,
  );

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // BODY STYLES — Descriptions, paragraphs
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // LABEL STYLES — Buttons, chips, badges, form labels
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const TextStyle labelLarge = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.43,
    color: AppColors.textPrimary,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.33,
    color: AppColors.textSecondary,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SPECIAL STYLES — Price, badge, discount
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const TextStyle priceMain = TextStyle(
    fontFamily: displayFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.2,
    color: AppColors.primary,
  );

  static const TextStyle priceOriginal = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.4,
    decoration: TextDecoration.lineThrough,
    color: AppColors.textDisabled,
  );

  static const TextStyle priceBadge = TextStyle(
    fontFamily: bodyFont,
    fontFamilyFallback: arabicFallback,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    color: AppColors.onError,
  );

  /// Build the complete TextTheme for Material 3
  static TextTheme get textTheme => const TextTheme(
    displayLarge:  displayLarge,
    displayMedium: displayMedium,
    displaySmall:  displaySmall,
    headlineLarge:  headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall:  headlineSmall,
    titleLarge:  titleLarge,
    titleMedium: titleMedium,
    titleSmall:  titleSmall,
    bodyLarge:  bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall:  bodySmall,
    labelLarge:  labelLarge,
    labelMedium: labelMedium,
    labelSmall:  labelSmall,
  );

  /// Dark theme text overrides
  static TextTheme get darkTextTheme => textTheme.apply(
    bodyColor: AppColors.darkTextPrimary,
    displayColor: AppColors.darkTextPrimary,
  );
}
