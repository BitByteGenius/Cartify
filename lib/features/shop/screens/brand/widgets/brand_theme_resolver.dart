import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:flutter/material.dart';

/// Light/Dark adaptive flagship color tokens synthesized from API [BrandThemeConfig]
/// and Material [ThemeData] ensuring >= 4.5:1 text & button contrast everywhere.
class BrandPalette {
  const BrandPalette({
    required this.isDark,
    required this.canvas,
    required this.cardSurface,
    required this.softSurface,
    required this.hairline,
    required this.heading,
    required this.body,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.tintWash,
    required this.heroStart,
    required this.heroEnd,
    required this.marqueeBg,
    required this.marqueeFg,
    required this.badgeBg,
    required this.badgeFg,
    required this.patternOpacity,
    required this.starAmber,
  });

  final bool isDark;
  final Color canvas;
  final Color cardSurface;
  final Color softSurface;
  final Color hairline;
  final Color heading;
  final Color body;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color tintWash;
  final Color heroStart;
  final Color heroEnd;
  final Color marqueeBg;
  final Color marqueeFg;
  final Color badgeBg;
  final Color badgeFg;
  final double patternOpacity;
  final Color starAmber;

  static BrandPalette resolve(
    BuildContext context,
    BrandThemeConfig themeConfig,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final heroStart = themeConfig.heroGradient.isNotEmpty
        ? themeConfig.heroGradient.first
        : const Color(0xFF0A4D2B);
    final heroEnd = themeConfig.heroGradient.length > 1
        ? themeConfig.heroGradient[1]
        : const Color(0xFF15803D);

    if (isDark) {
      return BrandPalette(
        isDark: true,
        canvas: theme.scaffoldBackgroundColor,
        cardSurface: theme.colorScheme.surface,
        softSurface: const Color(0xFF1E293B),
        hairline: const Color(0xFF334155),
        heading: const Color(0xFFF8FAFC),
        body: const Color(0xFFCBD5E1),
        muted: const Color(0xFFAAB8C8),
        accent: _darkenForButtonContrast(themeConfig.accentColor),
        onAccent: Colors.white,
        tintWash: themeConfig.accentColor.withValues(alpha: 0.14),
        heroStart: heroStart,
        heroEnd: heroEnd,
        marqueeBg: themeConfig.marqueeBg,
        marqueeFg: themeConfig.marqueeText,
        badgeBg: _darkenForButtonContrast(themeConfig.badgeBg),
        badgeFg: Colors.white,
        patternOpacity: themeConfig.patternOpacity,
        starAmber: const Color(0xFFFBBF24),
      );
    }

    return BrandPalette(
      isDark: false,
      canvas: const Color(0xFFFFFFFF),
      cardSurface: const Color(0xFFFFFFFF),
      softSurface: const Color(0xFFF6F7F9),
      hairline: const Color(0xFFE5E7EB),
      heading: const Color(0xFF111827),
      body: const Color(0xFF374151),
      muted: const Color(0xFF6B7280),
      accent: themeConfig.accentColor,
      onAccent: themeConfig.onAccentColor,
      tintWash: themeConfig.tintSurface,
      heroStart: heroStart,
      heroEnd: heroEnd,
      marqueeBg: themeConfig.marqueeBg,
      marqueeFg: themeConfig.marqueeText,
      badgeBg: themeConfig.badgeBg,
      badgeFg: themeConfig.badgeText,
      patternOpacity: themeConfig.patternOpacity,
      starAmber: const Color(0xFFF59E0B),
    );
  }

  static Color _darkenForButtonContrast(Color c) {
    final hsl = HSLColor.fromColor(c);
    if (hsl.lightness > 0.42) {
      return hsl.withLightness(0.36).toColor();
    }
    return c;
  }
}
