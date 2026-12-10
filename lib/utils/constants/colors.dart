import 'package:cartify/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Backwards-compatible alias delegating to [AppColors].
class TColors {
  TColors._();

  // Brand Colors
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color primaryLight = AppColors.primaryLight;
  static const Color secondary = AppColors.secondary;
  static const Color accent = AppColors.primaryLight;

  // App surface & dashboard header
  static const Color appSurface = AppColors.background;
  static const Color dashboardAppbarBackground = AppColors.primary;

  // Text Colors
  static const Color textPrimary = AppColors.heading;
  static const Color textSecondary = AppColors.body;
  static const Color textWhite = AppColors.onPrimary;

  // Background Colors
  static const Color light = AppColors.surfaceVariant;
  static const Color dark = AppColors.darkBackground;
  static const Color primaryBackground = AppColors.background;

  // Container Colors
  static const Color lightContainer = AppColors.surface;
  static const Color darkContainer = AppColors.darkSurfaceVariant;

  // Button Colors
  static const Color buttonPrimary = AppColors.primary;
  static const Color buttonSecondary = AppColors.primaryLight;
  static const Color buttonDisabled = AppColors.disabled;

  // Border & Divider Colors
  static const Color borderPrimary = AppColors.border;
  static const Color borderSecondary = AppColors.divider;

  // Status Colors
  static const Color error = AppColors.error;
  static const Color success = AppColors.success;
  static const Color warning = AppColors.warning;
  static const Color info = AppColors.info;

  // Neutral Colors
  static const Color black = AppColors.heading;
  static const Color darkerGrey = AppColors.darkSurfaceVariant;
  static const Color darkGrey = AppColors.body;
  static const Color grey = AppColors.border;
  static const Color softgrey = AppColors.surfaceVariant;
  static const Color white = AppColors.surface;
}
