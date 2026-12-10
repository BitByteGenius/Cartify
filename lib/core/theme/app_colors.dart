import 'package:flutter/material.dart';

/// Centralized color palette for the Cartify marketplace design system:
/// Forest Green + Warm Ivory + Champagne Gold.
class AppColors {
  AppColors._();

  // Brand Colors
  static const Color primary = Color(0xFF174D35);
  static const Color primaryDark = Color(0xFF103B29);
  static const Color primaryLight = Color(0xFFE0EFE5);
  static const Color secondary = Color(0xFFC69B59);

  // Background & Surface (Light)
  static const Color background = Color(0xFFF7F6F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEFF2ED);

  // Background & Surface (Dark)
  static const Color darkBackground = Color(0xFF111915);
  static const Color darkSurface = Color(0xFF18241E);
  static const Color darkSurfaceVariant = Color(0xFF223129);
  static const Color darkBorder = Color(0xFF2E3F35);
  static const Color darkDivider = Color(0xFF25352C);

  // Typography Colors
  static const Color heading = Color(0xFF202923);
  static const Color body = Color(0xFF66716A);
  static const Color hint = Color(0xFF929B94);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color darkHeading = Color(0xFFF4F6F4);
  static const Color darkBody = Color(0xFFB5C0B8);
  static const Color darkHint = Color(0xFF839088);

  // Borders & Dividers
  static const Color border = Color(0xFFE3E8E2);
  static const Color divider = Color(0xFFEDF0EB);

  // Status Colors
  static const Color success = Color(0xFF25834D);
  static const Color error = Color(0xFFD64545);
  static const Color warning = Color(0xFFD99A32);
  static const Color info = Color(0xFF3978C6);

  // Component-Specific Tokens
  static const Color discountBadgeBackground = Color(0xFFFCE8E4);
  static const Color discountBadgeText = Color(0xFFC24135);
  static const Color premiumBadge = Color(0xFFC69B59);
  static const Color searchField = Color(0xFFEFF2ED);
  static const Color navSelected = Color(0xFF174D35);
  static const Color navUnselected = Color(0xFF929B94);
  static const Color disabled = Color(0xFFD4DBD6);
  static const Color shadow = Color(0x14202923);
}
