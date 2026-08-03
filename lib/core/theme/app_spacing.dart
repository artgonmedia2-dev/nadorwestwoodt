import 'package:flutter/material.dart';

/// Nador West Wood — Spacing, Border Radius & Grid System
///
/// Base unit: 4px (all values are multiples of 4)
/// Follows a consistent 4px grid for visual harmony.

class AppSpacing {
  AppSpacing._();

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SPACING SCALE
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const double space1  = 4;   // Micro gaps — between icon and text
  static const double space2  = 8;   // Tight spacing — intra-component
  static const double space3  = 12;  // Small gaps — list item padding
  static const double space4  = 16;  // Default padding — screen margins
  static const double space5  = 20;  // Medium gaps — between form fields
  static const double space6  = 24;  // Section padding — card internal
  static const double space8  = 32;  // Large gaps — between sections
  static const double space10 = 40;  // XL gaps — major section dividers
  static const double space12 = 48;  // XXL sections — page header height
  static const double space16 = 64;  // Hero sections — top banner padding

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SCREEN LAYOUT
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const double screenPaddingH     = 16;  // Phone horizontal margin
  static const double screenPaddingHTablet = 24; // Tablet horizontal margin
  static const double contentMaxWidth    = 428;  // Max content width (iPhone 14 Pro Max)
  static const double bottomNavHeight    = 64;   // Bottom nav without safe area
  static const double bottomNavClearance = 80;   // Bottom padding for scroll content

  /// Standard screen padding (horizontal + top safe area consideration)
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenPaddingH,
  );

  /// Card internal padding
  static const EdgeInsets cardPadding = EdgeInsets.all(space4);

  /// Section padding (vertical space between sections)
  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(
    vertical: space8,
  );

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // BORDER RADIUS SYSTEM
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const double radiusXs   = 4;    // Chips, small tags
  static const double radiusSm   = 8;    // Inputs, small cards
  static const double radiusMd   = 12;   // Cards, buttons
  static const double radiusLg   = 16;   // Modals, sheets
  static const double radiusXl   = 24;   // Featured cards, hero elements
  static const double radius2xl  = 32;   // Hero elements, bottom sheets
  static const double radiusFull = 9999; // Pills, avatars, search bar

  /// Pre-built BorderRadius for common use
  static final BorderRadius borderRadiusXs   = BorderRadius.circular(radiusXs);
  static final BorderRadius borderRadiusSm   = BorderRadius.circular(radiusSm);
  static final BorderRadius borderRadiusMd   = BorderRadius.circular(radiusMd);
  static final BorderRadius borderRadiusLg   = BorderRadius.circular(radiusLg);
  static final BorderRadius borderRadiusXl   = BorderRadius.circular(radiusXl);
  static final BorderRadius borderRadius2xl  = BorderRadius.circular(radius2xl);
  static final BorderRadius borderRadiusFull = BorderRadius.circular(radiusFull);

  /// Top-only radius for sliding panels / bottom sheet content
  static const BorderRadius borderRadiusTopLg = BorderRadius.only(
    topLeft: Radius.circular(radiusLg),
    topRight: Radius.circular(radiusLg),
  );

  static const BorderRadius borderRadiusTop2xl = BorderRadius.only(
    topLeft: Radius.circular(28),
    topRight: Radius.circular(28),
  );

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // COMPONENT DIMENSIONS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const double buttonHeight       = 52;  // Primary button height
  static const double buttonHeightSm     = 40;  // Small button
  static const double buttonHeightLg     = 56;  // Large button
  static const double inputHeight        = 56;  // Text field height
  static const double searchBarHeight    = 48;  // Search bar
  static const double chipHeight         = 36;  // Filter chips
  static const double iconButtonSize     = 44;  // Touch target (min 48dp for a11y)
  static const double iconSize           = 24;  // Standard icon
  static const double iconSizeSm         = 20;  // Small icon
  static const double iconSizeLg         = 28;  // Large icon
  static const double avatarSizeSm       = 32;  // Small avatar
  static const double avatarSizeMd       = 44;  // Medium avatar
  static const double avatarSizeLg       = 64;  // Large avatar
  static const double categoryIconSize   = 52;  // Category circle icon
  static const double productImageHeight = 200; // Product card image section
  static const double heroBannerHeight   = 200; // Home hero banner
  static const double otpFieldSize       = 52;  // OTP input box width
  static const double otpFieldHeight     = 56;  // OTP input box height
  static const double handleBarWidth     = 32;  // Bottom sheet handle
  static const double handleBarHeight    = 4;   // Bottom sheet handle
}
