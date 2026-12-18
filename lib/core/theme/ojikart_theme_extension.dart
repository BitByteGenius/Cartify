import 'dart:math' as math;

import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:flutter/material.dart';

/// Computes WCAG 2.1 contrast ratio between two colors (`1.0` to `21.0`).
double wcagContrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

/// Ensures [candidate] meets at least [minRatio] (default WCAG AA `4.5:1`)
/// against [background], adjusting lightness safely or picking black/white.
Color ensureAccessibleForeground(
  Color candidate,
  Color background, {
  double minRatio = 4.5,
}) {
  if (wcagContrastRatio(candidate, background) >= minRatio) {
    return candidate;
  }
  final whiteRatio = wcagContrastRatio(Colors.white, background);
  final darkRatio = wcagContrastRatio(const Color(0xFF111827), background);
  return whiteRatio >= darkRatio ? Colors.white : const Color(0xFF111827);
}

/// Darkens or tunes an accent background so white text achieves >= 4.5:1.
Color ensureButtonAccentBg(Color base, {bool isDark = false}) {
  var hsl = HSLColor.fromColor(base);
  if (isDark) {
    hsl = hsl.withLightness(hsl.lightness.clamp(0.32, 0.42));
  } else {
    hsl = hsl.withLightness(hsl.lightness.clamp(0.24, 0.38));
  }
  var candidate = hsl.toColor();
  var guard = 0;
  while (wcagContrastRatio(Colors.white, candidate) < 4.5 && guard < 12) {
    hsl = hsl.withLightness((hsl.lightness - 0.03).clamp(0.14, 0.9));
    candidate = hsl.toColor();
    guard++;
  }
  return candidate;
}

/// Server-configurable & built-in curated OjiKart accent theme preset.
class ThemeAccentPreset {
  const ThemeAccentPreset({
    required this.key,
    required this.label,
    required this.primary,
    required this.primaryDarkMode,
    required this.tintLight,
    required this.heroStart,
    required this.heroEnd,
  });

  final String key;
  final String label;
  final Color primary;
  final Color primaryDarkMode;
  final Color tintLight;
  final Color heroStart;
  final Color heroEnd;

  static const ThemeAccentPreset emerald = ThemeAccentPreset(
    key: 'emerald',
    label: 'OjiKart Emerald',
    primary: Color(0xFF0C831F),
    primaryDarkMode: Color(0xFF15803D),
    tintLight: Color(0xFFEDF8F0),
    heroStart: Color(0xFF0A4D2B),
    heroEnd: Color(0xFF15803D),
  );

  static const ThemeAccentPreset limeFresh = ThemeAccentPreset(
    key: 'lime_fresh',
    label: 'Citrus Harvest',
    primary: Color(0xFF3F6212),
    primaryDarkMode: Color(0xFF4D7C0F),
    tintLight: Color(0xFFF4FCE3),
    heroStart: Color(0xFF365314),
    heroEnd: Color(0xFF4D7C0F),
  );

  static const ThemeAccentPreset royalBlue = ThemeAccentPreset(
    key: 'royal_blue',
    label: 'Midnight Sapphire',
    primary: Color(0xFF1D4ED8),
    primaryDarkMode: Color(0xFF2563EB),
    tintLight: Color(0xFFEFF6FF),
    heroStart: Color(0xFF1E3A8A),
    heroEnd: Color(0xFF2563EB),
  );

  static const ThemeAccentPreset berryPop = ThemeAccentPreset(
    key: 'berry_pop',
    label: 'Berry Rush',
    primary: Color(0xFFBE185D),
    primaryDarkMode: Color(0xFFDB2777),
    tintLight: Color(0xFFFDF2F8),
    heroStart: Color(0xFF831843),
    heroEnd: Color(0xFFBE185D),
  );

  static const ThemeAccentPreset amberWarm = ThemeAccentPreset(
    key: 'amber_warm',
    label: 'Saffron Spice',
    primary: Color(0xFFB45309),
    primaryDarkMode: Color(0xFFC2410C),
    tintLight: Color(0xFFFFFBEB),
    heroStart: Color(0xFF78350F),
    heroEnd: Color(0xFFB45309),
  );

  static const ThemeAccentPreset tealOcean = ThemeAccentPreset(
    key: 'teal_ocean',
    label: 'Coastal Teal',
    primary: Color(0xFF0F766E),
    primaryDarkMode: Color(0xFF0D9488),
    tintLight: Color(0xFFF0FDFA),
    heroStart: Color(0xFF134E4A),
    heroEnd: Color(0xFF0F766E),
  );

  static const List<ThemeAccentPreset> defaults = [
    emerald,
    limeFresh,
    royalBlue,
    berryPop,
    amberWarm,
    tealOcean,
  ];

  static ThemeAccentPreset resolve(
    String key, {
    List<ThemeAccentPreset> catalog = defaults,
  }) {
    final norm = key.trim().toLowerCase();
    for (final p in catalog) {
      if (p.key == norm) return p;
    }
    return emerald;
  }

  factory ThemeAccentPreset.fromJson(Map<String, dynamic> json) {
    final primaryRaw = parsePromoColor(
      json['primaryHex'] ?? json['seedHex'],
      emerald.primary,
    );
    final primarySafe = ensureButtonAccentBg(primaryRaw);
    final darkRaw = parsePromoColor(
      json['primaryDarkHex'],
      primaryRaw,
    );
    final darkSafe = ensureButtonAccentBg(darkRaw, isDark: true);
    return ThemeAccentPreset(
      key: '${json['key'] ?? 'emerald'}',
      label: '${json['label'] ?? 'OjiKart Emerald'}',
      primary: primarySafe,
      primaryDarkMode: darkSafe,
      tintLight: parsePromoColor(json['tintHex'], primarySafe.withValues(alpha: 0.1)),
      heroStart: parsePromoColor(json['heroStartHex'], primarySafe),
      heroEnd: parsePromoColor(json['heroEndHex'], darkSafe),
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'primaryHex': promoColorToHex(primary),
        'primaryDarkHex': promoColorToHex(primaryDarkMode),
        'tintHex': promoColorToHex(tintLight),
        'heroStartHex': promoColorToHex(heroStart),
        'heroEndHex': promoColorToHex(heroEnd),
      };
}

/// Custom OjiKart design tokens exposed directly via `Theme.of(context).extension`.
class OjiKartThemeExtension extends ThemeExtension<OjiKartThemeExtension> {
  const OjiKartThemeExtension({
    required this.accentKey,
    required this.accent,
    required this.onAccent,
    required this.surfaceSubtle,
    required this.cardBg,
    required this.hairline,
    required this.discountBadgeBg,
    required this.discountBadgeFg,
    required this.successTint,
    required this.warningTint,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.heroGradient,
    required this.cartBagFg,
    required this.heading,
    required this.body,
    required this.muted,
  });

  final String accentKey;
  final Color accent;
  final Color onAccent;
  final Color surfaceSubtle;
  final Color cardBg;
  final Color hairline;
  final Color discountBadgeBg;
  final Color discountBadgeFg;
  final Color successTint;
  final Color warningTint;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final List<Color> heroGradient;
  final Color cartBagFg;
  final Color heading;
  final Color body;
  final Color muted;

  Color get elevatedCardBg => cardBg;
  Color get hairlineBorder => hairline;
  Color get mutedText => muted;
  Color get accentSoftBg => successTint;
  Color get accessiblePrimary => ensureAccessibleForeground(accent, cardBg);
  Color get ctaBg => accent;
  Color get ctaFg => onAccent;

  static OjiKartThemeExtension of(BuildContext context) {
    final ext = Theme.of(context).extension<OjiKartThemeExtension>();
    if (ext != null) return ext;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? fromPreset(ThemeAccentPreset.emerald, isDark: true)
        : fromPreset(ThemeAccentPreset.emerald, isDark: false);
  }

  static OjiKartThemeExtension fromPreset(
    ThemeAccentPreset preset, {
    required bool isDark,
    bool trueBlackAmoled = false,
  }) {
    if (isDark) {
      final accentBg = ensureButtonAccentBg(preset.primaryDarkMode, isDark: true);
      final onAcc = ensureAccessibleForeground(Colors.white, accentBg);
      final card = trueBlackAmoled ? const Color(0xFF0C0F0D) : AppColors.darkSurface;
      return OjiKartThemeExtension(
        accentKey: preset.key,
        accent: accentBg,
        onAccent: onAcc,
        surfaceSubtle: trueBlackAmoled
            ? const Color(0xFF151916)
            : AppColors.darkSurfaceVariant,
        cardBg: card,
        hairline: trueBlackAmoled
            ? const Color(0xFF232B26)
            : AppColors.darkBorder,
        discountBadgeBg: accentBg,
        discountBadgeFg: onAcc,
        successTint: accentBg.withValues(alpha: 0.18),
        warningTint: const Color(0xFF422C0E),
        shimmerBase: const Color(0xFF1D2922),
        shimmerHighlight: const Color(0xFF2B3C32),
        heroGradient: [preset.heroStart, preset.heroEnd],
        cartBagFg: AppColors.darkHeading,
        heading: AppColors.darkHeading,
        body: AppColors.darkBody,
        muted: const Color(0xFFA7B8AE),
      );
    }

    final accentBg = ensureButtonAccentBg(preset.primary, isDark: false);
    final onAcc = ensureAccessibleForeground(Colors.white, accentBg);
    return OjiKartThemeExtension(
      accentKey: preset.key,
      accent: accentBg,
      onAccent: onAcc,
      surfaceSubtle: const Color(0xFFF5F7F5),
      cardBg: const Color(0xFFFFFFFF),
      hairline: const Color(0xFFE5E7EB),
      discountBadgeBg: accentBg,
      discountBadgeFg: onAcc,
      successTint: preset.tintLight,
      warningTint: const Color(0xFFFEF3C7),
      shimmerBase: const Color(0xFFEAECEF),
      shimmerHighlight: const Color(0xFFF8FAFC),
      heroGradient: [preset.heroStart, preset.heroEnd],
      cartBagFg: const Color(0xFF111827),
      heading: const Color(0xFF111827),
      body: const Color(0xFF374151),
      muted: const Color(0xFF6B7280),
    );
  }

  @override
  OjiKartThemeExtension copyWith({
    String? accentKey,
    Color? accent,
    Color? onAccent,
    Color? surfaceSubtle,
    Color? cardBg,
    Color? hairline,
    Color? discountBadgeBg,
    Color? discountBadgeFg,
    Color? successTint,
    Color? warningTint,
    Color? shimmerBase,
    Color? shimmerHighlight,
    List<Color>? heroGradient,
    Color? cartBagFg,
    Color? heading,
    Color? body,
    Color? muted,
  }) {
    return OjiKartThemeExtension(
      accentKey: accentKey ?? this.accentKey,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      cardBg: cardBg ?? this.cardBg,
      hairline: hairline ?? this.hairline,
      discountBadgeBg: discountBadgeBg ?? this.discountBadgeBg,
      discountBadgeFg: discountBadgeFg ?? this.discountBadgeFg,
      successTint: successTint ?? this.successTint,
      warningTint: warningTint ?? this.warningTint,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      heroGradient: heroGradient ?? this.heroGradient,
      cartBagFg: cartBagFg ?? this.cartBagFg,
      heading: heading ?? this.heading,
      body: body ?? this.body,
      muted: muted ?? this.muted,
    );
  }

  @override
  OjiKartThemeExtension lerp(
    covariant ThemeExtension<OjiKartThemeExtension>? other,
    double t,
  ) {
    if (other is! OjiKartThemeExtension) return this;
    return OjiKartThemeExtension(
      accentKey: t < 0.5 ? accentKey : other.accentKey,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      onAccent: Color.lerp(onAccent, other.onAccent, t) ?? onAccent,
      surfaceSubtle:
          Color.lerp(surfaceSubtle, other.surfaceSubtle, t) ?? surfaceSubtle,
      cardBg: Color.lerp(cardBg, other.cardBg, t) ?? cardBg,
      hairline: Color.lerp(hairline, other.hairline, t) ?? hairline,
      discountBadgeBg:
          Color.lerp(discountBadgeBg, other.discountBadgeBg, t) ??
              discountBadgeBg,
      discountBadgeFg:
          Color.lerp(discountBadgeFg, other.discountBadgeFg, t) ??
              discountBadgeFg,
      successTint: Color.lerp(successTint, other.successTint, t) ?? successTint,
      warningTint: Color.lerp(warningTint, other.warningTint, t) ?? warningTint,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t) ?? shimmerBase,
      shimmerHighlight:
          Color.lerp(shimmerHighlight, other.shimmerHighlight, t) ??
              shimmerHighlight,
      heroGradient: t < 0.5 ? heroGradient : other.heroGradient,
      cartBagFg: Color.lerp(cartBagFg, other.cartBagFg, t) ?? cartBagFg,
      heading: Color.lerp(heading, other.heading, t) ?? heading,
      body: Color.lerp(body, other.body, t) ?? body,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
    );
  }
}
