import 'package:flutter/material.dart';

/// Nador Westwood design tokens and premium minimalist theme.
///
/// Accent selection:
/// - Warm amber is used as primary accent to reflect engineered wood craft,
///   warmth, and material authenticity.
class NwTheme {
  static const String uiFontFamily = 'DM Sans';
  static const String headingFontFamily = 'Sora';

  // Spacing
  static const double spacing4 = 4;
  static const double spacing8 = 8;
  static const double spacing12 = 12;
  static const double spacing16 = 16;
  static const double spacing24 = 24;
  static const double spacing32 = 32;
  static const double spacing48 = 48;

  // Radius
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 20;
  static const double radiusXl = 32;

  // Elevation
  static const double elevation0 = 0;
  static const double elevation1 = 1;
  static const double elevation3 = 3;

  // Neutral + accent palette
  static const Color warmWhite = Color(0xFFF8F6F1);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color deepCharcoal = Color(0xFF1F2523);
  static const Color mutedCharcoal = Color(0xFF5A625F);
  static const Color warmSand = Color(0xFFE8DFC8);
  static const Color accentAmber = Color(0xFFC9952D);
  static const Color accentAmberDark = Color(0xFF9A741F);
  static const Color success = Color(0xFF2E7D32);
  static const Color danger = Color(0xFFC62828);
  static const Color border = Color(0xFFE7E1D3);

  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: accentAmber,
    onPrimary: Colors.white,
    primaryContainer: warmSand,
    onPrimaryContainer: deepCharcoal,
    secondary: deepCharcoal,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFEEF1EF),
    onSecondaryContainer: deepCharcoal,
    tertiary: warmSand,
    onTertiary: deepCharcoal,
    error: danger,
    onError: Colors.white,
    errorContainer: Color(0xFFF9E4E4),
    onErrorContainer: danger,
    surface: surfaceWhite,
    onSurface: deepCharcoal,
    onSurfaceVariant: mutedCharcoal,
    outline: border,
    outlineVariant: Color(0xFFF0EBDE),
    shadow: Color(0x22000000),
    scrim: Color(0x55000000),
    inverseSurface: deepCharcoal,
    onInverseSurface: Colors.white,
    inversePrimary: Color(0xFFF5C96F),
  );

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: headingFontFamily,
      fontSize: 40,
      height: 1.1,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: deepCharcoal,
    ),
    displayMedium: TextStyle(
      fontFamily: headingFontFamily,
      fontSize: 34,
      height: 1.15,
      fontWeight: FontWeight.w700,
      color: deepCharcoal,
    ),
    displaySmall: TextStyle(
      fontFamily: headingFontFamily,
      fontSize: 30,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: deepCharcoal,
    ),
    headlineLarge: TextStyle(
      fontFamily: headingFontFamily,
      fontSize: 26,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: deepCharcoal,
    ),
    headlineMedium: TextStyle(
      fontFamily: headingFontFamily,
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w600,
      color: deepCharcoal,
    ),
    headlineSmall: TextStyle(
      fontFamily: headingFontFamily,
      fontSize: 20,
      height: 1.25,
      fontWeight: FontWeight.w600,
      color: deepCharcoal,
    ),
    titleLarge: TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 18,
      height: 1.3,
      fontWeight: FontWeight.w700,
      color: deepCharcoal,
    ),
    titleMedium: TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 16,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: deepCharcoal,
    ),
    titleSmall: TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 14,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: deepCharcoal,
    ),
    bodyLarge: TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 16,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: deepCharcoal,
    ),
    bodyMedium: TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 14,
      height: 1.45,
      fontWeight: FontWeight.w400,
      color: deepCharcoal,
    ),
    bodySmall: TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 12,
      height: 1.4,
      fontWeight: FontWeight.w400,
      color: mutedCharcoal,
    ),
    labelLarge: TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 14,
      height: 1.25,
      fontWeight: FontWeight.w600,
      color: deepCharcoal,
    ),
    labelMedium: TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 12,
      height: 1.25,
      fontWeight: FontWeight.w500,
      color: mutedCharcoal,
    ),
    labelSmall: TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 11,
      height: 1.2,
      fontWeight: FontWeight.w500,
      color: mutedCharcoal,
    ),
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: warmWhite,
      textTheme: textTheme,
      fontFamily: uiFontFamily,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: deepCharcoal,
        elevation: elevation0,
        scrolledUnderElevation: elevation0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(
          size: 22,
          color: deepCharcoal,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: elevation1,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: const BorderSide(color: border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spacing16,
          vertical: spacing16,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: mutedCharcoal),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: accentAmber, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: danger),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: elevation0,
          minimumSize: const Size(48, 48),
          backgroundColor: accentAmber,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacing16,
            vertical: spacing12,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: border),
          foregroundColor: deepCharcoal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: deepCharcoal,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceWhite,
        selectedItemColor: accentAmber,
        unselectedItemColor: mutedCharcoal,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        elevation: elevation1,
      ),
    );
  }
}
