import 'package:flutter/material.dart';

class AppColors {
  // MotoCar Custom Official Palette (https://moto-car-custom-ten.vercel.app/)

  // Brand & CTA Colors
  static const Color primary = Color(
    0xFFF97316,
  ); // Racing Orange (#F97316) for primary CTAs and prices
  static const Color racingOrange = Color(0xFFF97316);
  static const Color primaryLight = Color(
    0xFFEA580C,
  ); // Deep Racing Orange for Light mode contrast

  // Badges & Installation Buttons
  static const Color secondary = Color(
    0xFF06B6D4,
  ); // Electric Cyan (#06B6D4) for CUSTOM/AUTO badges & booking
  static const Color electricCyan = Color(0xFF06B6D4);
  static const Color secondaryLight = Color(0xFF0891B2);

  // Status & Utility Colors
  static const Color emerald = Color(
    0xFF10B981,
  ); // Emerald (#10B981) for Fitment Certified / In Stock
  static const Color fitmentCertified = Color(0xFF10B981);
  static const Color inStock = Color(0xFF10B981);
  static const Color fitmentGuaranteed = Color(0xFF10B981);

  static const Color crimson = Color(
    0xFFEF4444,
  ); // Crimson (#EF4444) for discount pills & errors
  static const Color discount = Color(0xFFEF4444);
  static const Color error = Color(0xFFEF4444);
  static const Color crimsonLight = Color(0xFFDC2626);

  static const Color amber = Color(
    0xFFF59E0B,
  ); // Amber (#F59E0B) for star ratings & warnings
  static const Color starRating = Color(0xFFF59E0B);
  static const Color accentGold = Color(0xFFF59E0B);
  static const Color amberLight = Color(0xFFD97706);

  // Dark Mode Surface & Background (Obsidian & Dark Slate)
  static const Color background = Color(
    0xFF070A10,
  ); // Obsidian background (#070A10)
  static const Color surface = Color(0xFF111827); // Dark slate cards (#111827)
  static const Color surfaceElevated = Color(
    0xFF1F2937,
  ); // Elevated surface (#1F2937)
  static const Color border = Color(0xFF1F2937); // Border (#1F2937)
  static const Color obsidianBg = background;
  static const Color cardSlate = surface;
  static const Color borderSlate = border;

  // Light Mode Palette (Clean contrast for toggled screens)
  static const Color backgroundLight = Color(
    0xFFF8FAFC,
  ); // Clean Slate-50 background
  static const Color surfaceLight = Color(0xFFFFFFFF); // Clean Pure White cards
  static const Color surfaceElevatedLight = Color(0xFFF1F5F9); // Slate-100 tile
  static const Color borderLight = Color(0xFFE2E8F0); // Slate-200 border

  // Text Colors - Dark Mode
  static const Color textPrimary = Color(0xFFF8FAFC); // Slate-50
  static const Color textSecondary = Color(0xFF94A3B8); // Slate-400
  static const Color textMuted = Color(0xFF64748B); // Slate-500

  // Text Colors - Light Mode
  static const Color textPrimaryLight = Color(
    0xFF0F172A,
  ); // Slate-900 high contrast
  static const Color textSecondaryLight = Color(0xFF475569); // Slate-600
  static const Color textMutedLight = Color(0xFF94A3B8); // Slate-400
}
