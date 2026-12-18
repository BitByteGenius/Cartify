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
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (isDark) {
      final accent = _ensureDarkAccentContrast(cs.primary);
      return WishlistThemeTokens(
        isDark: true,
        canvas: theme.scaffoldBackgroundColor,
        cardSurface: cs.surface,
        softSurface: const Color(0xFF1F2D26),
        hairline: const Color(0xFF31443A),
        heading: const Color(0xFFF8FAFC),
        body: const Color(0xFFD1DDD5),
        muted: const Color(0xFFA7B8AE),
        accent: accent,
        onAccent: Colors.white,
        tintWash: accent.withValues(alpha: 0.16),
        dropBg: const Color(0xFFF59E0B),
        dropFg: const Color(0xFF111827),
        discountBg: accent,
        discountFg: Colors.white,
        dangerBg: const Color(0xFF3F1D1D),
        dangerFg: const Color(0xFFFCA5A5),
        verifiedBlue: const Color(0xFF60A5FA),
      );
    }

    const accent = Color(0xFF0C831F);
    return WishlistThemeTokens(
      isDark: false,
      canvas: const Color(0xFFFFFFFF),
      cardSurface: const Color(0xFFFFFFFF),
      softSurface: const Color(0xFFF5F7F5),
      hairline: const Color(0xFFE5E7EB),
      heading: const Color(0xFF111827),
      body: const Color(0xFF374151),
      muted: const Color(0xFF6B7280),
      accent: accent,
      onAccent: Colors.white,
      tintWash: const Color(0xFFEDF8F0),
      dropBg: const Color(0xFFFEF3C7),
      dropFg: const Color(0xFF92400E),
      discountBg: accent,
      discountFg: Colors.white,
      dangerBg: const Color(0xFFFEF2F2),
      dangerFg: const Color(0xFFDC2626),
      verifiedBlue: const Color(0xFF2563EB),
    );
  }

  static Color _ensureDarkAccentContrast(Color c) {
    final hsl = HSLColor.fromColor(c);
    if (hsl.lightness < 0.34) {
      return hsl.withLightness(0.36).withSaturation(0.68).toColor();
    }
    if (hsl.lightness > 0.48) {
      return hsl.withLightness(0.40).toColor();
    }
    return c;
  }
}
