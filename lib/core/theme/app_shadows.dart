import 'package:flutter/material.dart';

/// Nador West Wood — Elevation & Shadow System
///
/// 6-level elevation system following Material 3 principles
/// with warm-tinted shadows for brand cohesion.

class AppShadows {
  AppShadows._();

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // ELEVATION LEVELS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Elevation 0 — Flat surfaces (no shadow)
  static const List<BoxShadow> elevation0 = [];

  /// Elevation 1 — Subtle card shadow (resting cards, chips)
  static const List<BoxShadow> elevation1 = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x05000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  /// Elevation 2 — Floating card (hovered cards, floating buttons)
  static const List<BoxShadow> elevation2 = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  /// Elevation 3 — Bottom sheet, sticky headers
  static const List<BoxShadow> elevation3 = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  /// Elevation 4 — Modal dialog, drawers
  static const List<BoxShadow> elevation4 = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 32,
      offset: Offset(0, 16),
    ),
  ];

  /// Elevation 5 — Navigation drawer, top-level overlays
  static const List<BoxShadow> elevation5 = [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 48,
      offset: Offset(0, 24),
    ),
  ];

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // SPECIAL SHADOWS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Gold glow shadow for premium CTA buttons
  static const List<BoxShadow> goldGlow = [
    BoxShadow(
      color: Color(0x40AD851B), // secondary at 25%
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x1AAD851B), // secondary at 10%
      blurRadius: 32,
      offset: Offset(0, 8),
    ),
  ];

  /// Primary color glow for main action buttons
  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: Color(0x404B3621), // primary at 25%
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  /// Bottom navigation top shadow
  static const List<BoxShadow> bottomNavShadow = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 8,
      offset: Offset(0, -2),
    ),
  ];

  /// Top app bar bottom shadow (scrolled state)
  static const List<BoxShadow> appBarShadow = [
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // DARK MODE ELEVATION OVERLAYS
  // Surface tint overlays for dark mode depth
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  static const Color darkElevation0dp  = Color(0xFF151311); // 0% tint
  static const Color darkElevation1dp  = Color(0xFF1E1B18); // 5% tint
  static const Color darkElevation2dp  = Color(0xFF231F1D); // 8% tint
  static const Color darkElevation3dp  = Color(0xFF2A2623); // 11% tint
  static const Color darkElevation4dp  = Color(0xFF2E2926); // 12% tint
  static const Color darkElevation6dp  = Color(0xFF332E2B); // 14% tint
  static const Color darkElevation8dp  = Color(0xFF383330); // 15% tint
  static const Color darkElevation12dp = Color(0xFF3D3835); // 16% tint
  static const Color darkElevation16dp = Color(0xFF413C39); // 17% tint
  static const Color darkElevation24dp = Color(0xFF46413E); // 18% tint
}
