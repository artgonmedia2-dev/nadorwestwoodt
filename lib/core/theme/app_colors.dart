import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors (Premium Nador Westwood - Slate & Soft Gold)
  static const Color primary = Color(0xFF0F172A); // Deep Slate / Navy Black
  static const Color secondary = Color(0xFFC5A059); // Premium Soft Gold
  static const Color accent = Color(0xFFE2E8F0); // Light neutral accent

  // Background & Surface
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  
  static const Color backgroundDark = Color(0xFF09090B);
  static const Color surfaceDark = Color(0xFF18181B);

  // Typography Colors
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textMutedLight = Color(0xFF94A3B8);

  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFFA1A1AA);
  static const Color textMutedDark = Color(0xFF71717A);

  // Semantic Colors
  static const Color error = Color(0xFFEF4444);
  static const Color errorBackground = Color(0xFFFEF2F2);
  static const Color success = Color(0xFF10B981);
  static const Color successBackground = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Borders & Dividers
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderDark = Color(0xFF27272A);

  // Shimmer colors for loading
  // Shimmer colors for loading
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF1F5F9);

  // Legacy aliases for existing app typography compatibility
  static const Color textPrimary = textPrimaryLight;
  static const Color textSecondary = textSecondaryLight;
  static const Color textDisabled = Color(0xFF94A3B8);
  static const Color onError = Colors.white;
  static const Color darkTextPrimary = textPrimaryDark;
}
