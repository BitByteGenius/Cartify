import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:flutter/material.dart';

/// Bright, modern quick-commerce surface/text/border tokens that seamlessly
/// adapt between Light Default and Dark Theme without hardcoded green fills.
class PdpThemeTokens {
  const PdpThemeTokens({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.softSurface,
    required this.sectionDivider,
    required this.hairline,
    required this.heading,
    required this.body,
    required this.muted,
    required this.emerald,
    required this.buttonBg,
    required this.onButtonBg,
    required this.emeraldSoft,
    required this.discountBg,
    required this.discountText,
    required this.verifiedBlue,
    required this.badgeCoralBg,
    required this.badgeCoralText,
    required this.starAmber,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color softSurface;
  final Color sectionDivider;
  final Color hairline;
  final Color heading;
  final Color body;
  final Color muted;
  final Color emerald;
  final Color buttonBg;
  final Color onButtonBg;
  final Color emeraldSoft;
  final Color discountBg;
  final Color discountText;
  final Color verifiedBlue;
  final Color badgeCoralBg;
  final Color badgeCoralText;
  final Color starAmber;

  Color get discountBlue => verifiedBlue;

  factory PdpThemeTokens.of(BuildContext context) {
    final theme = Theme.of(context);
    final ext = OjiKartThemeExtension.of(context);
    final isDark = theme.brightness == Brightness.dark;
    if (isDark) {
      return PdpThemeTokens(
        isDark: true,
        background: theme.scaffoldBackgroundColor,
        surface: ext.cardBg,
        softSurface: ext.surfaceSubtle,
        sectionDivider: const Color(0xFF0F172A),
        hairline: ext.hairline,
        heading: ext.heading,
        body: ext.body,
        muted: ext.muted,
        emerald: ext.accent,
        buttonBg: ext.accent,
        onButtonBg: ext.onAccent,
        emeraldSoft: ext.successTint,
        discountBg: ext.discountBadgeBg,
        discountText: ext.discountBadgeFg,
        verifiedBlue: const Color(0xFF60A5FA),
        badgeCoralBg: const Color(0xFF3B1A1A),
        badgeCoralText: const Color(0xFFFCA5A5),
        starAmber: const Color(0xFFFBBF24),
      );
    }

    return PdpThemeTokens(
      isDark: false,
      background: const Color(0xFFFFFFFF),
      surface: ext.cardBg,
      softSurface: ext.surfaceSubtle,
      sectionDivider: const Color(0xFFF3F4F6),
      hairline: ext.hairline,
      heading: ext.heading,
      body: ext.body,
      muted: ext.muted,
      emerald: ext.accent,
      buttonBg: ext.accent,
      onButtonBg: ext.onAccent,
      emeraldSoft: ext.successTint,
      discountBg: ext.discountBadgeBg,
      discountText: ext.discountBadgeFg,
      verifiedBlue: const Color(0xFF2563EB),
      badgeCoralBg: const Color(0xFFFEF2F2),
      badgeCoralText: const Color(0xFFDC2626),
      starAmber: const Color(0xFFF59E0B),
    );
  }
}

/// FSSAI compliant vegetarian / non-vegetarian / egg square indicator emblem.
class PdpDietBadge extends StatelessWidget {
  const PdpDietBadge({
    super.key,
    required this.dietType,
    this.size = 18.0,
  });

  final ProductDietType dietType;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (dietType == ProductDietType.none) return const SizedBox.shrink();

    final color = dietType == ProductDietType.veg
        ? const Color(0xFF0C831F)
        : dietType == ProductDietType.egg
            ? const Color(0xFFD97706)
            : const Color(0xFF991B1B);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1.4),
      ),
      alignment: Alignment.center,
      child: dietType == ProductDietType.nonVeg
          ? CustomPaint(
              size: Size(size * 0.48, size * 0.44),
              painter: _DietTrianglePainter(color),
            )
          : Container(
              width: size * 0.46,
              height: size * 0.46,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
    );
  }
}

class _DietTrianglePainter extends CustomPainter {
  const _DietTrianglePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DietTrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Circular translucent / hairline action button with accessible >= 44dp hit target.
class PdpCircleActionButton extends StatelessWidget {
  const PdpCircleActionButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.diameter = 38.0,
    this.iconColor,
    this.backgroundColor,
    this.borderColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final double diameter;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: InkResponse(
          onTap: onTap,
          radius: diameter * 0.65,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Center(
              child: Container(
                width: diameter,
                height: diameter,
                decoration: BoxDecoration(
                  color: backgroundColor ??
                      tokens.surface.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: borderColor ?? tokens.hairline,
                    width: 0.9,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 4,
                      offset: Offset(0, 1.5),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: 19,
                    color: iconColor ?? tokens.heading,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
