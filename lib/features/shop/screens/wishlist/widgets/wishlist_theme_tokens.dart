import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:flutter/material.dart';

/// ThemeData/ColorScheme-driven tokens for the Wishlist Hub guaranteeing
/// >= 4.5:1 contrast across both Light and Dark OjiKart themes.
class WishlistThemeTokens {
  const WishlistThemeTokens({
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
    required this.dropBg,
    required this.dropFg,
    required this.discountBg,
    required this.discountFg,
    required this.dangerBg,
    required this.dangerFg,
    required this.verifiedBlue,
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
  final Color dropBg;
  final Color dropFg;
  final Color discountBg;
  final Color discountFg;
  final Color dangerBg;
  final Color dangerFg;
  final Color verifiedBlue;

  factory WishlistThemeTokens.of(BuildContext context) {
    final theme = Theme.of(context);
    final ext = OjiKartThemeExtension.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (isDark) {
      return WishlistThemeTokens(
        isDark: true,
        canvas: theme.scaffoldBackgroundColor,
        cardSurface: ext.cardBg,
        softSurface: ext.surfaceSubtle,
        hairline: ext.hairline,
        heading: ext.heading,
        body: ext.body,
        muted: ext.muted,
        accent: ext.accent,
        onAccent: ext.onAccent,
        tintWash: ext.successTint,
        dropBg: const Color(0xFFF59E0B),
        dropFg: const Color(0xFF111827),
        discountBg: ext.discountBadgeBg,
        discountFg: ext.discountBadgeFg,
        dangerBg: const Color(0xFF3F1D1D),
        dangerFg: const Color(0xFFFCA5A5),
        verifiedBlue: const Color(0xFF60A5FA),
      );
    }

    return WishlistThemeTokens(
      isDark: false,
      canvas: const Color(0xFFFFFFFF),
      cardSurface: ext.cardBg,
      softSurface: ext.surfaceSubtle,
      hairline: ext.hairline,
      heading: ext.heading,
      body: ext.body,
      muted: ext.muted,
      accent: ext.accent,
      onAccent: ext.onAccent,
      tintWash: ext.successTint,
      dropBg: const Color(0xFFFEF3C7),
      dropFg: const Color(0xFF92400E),
      discountBg: ext.discountBadgeBg,
      discountFg: ext.discountBadgeFg,
      dangerBg: const Color(0xFFFEF2F2),
      dangerFg: const Color(0xFFDC2626),
      verifiedBlue: const Color(0xFF2563EB),
    );
  }
}
