import 'dart:math' as math;

import 'package:cartify/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Crisp squircle brand emblem for **OjiKart** (`68dp x 68dp`, `18dp` radius)
/// centered over the marquee-to-form gradient transition.
class OjiKartBrandLogo extends StatelessWidget {
  const OjiKartBrandLogo({
    super.key,
    this.size = 68.0,
    this.borderRadius = 18.0,
  });

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('ojikart_brand_logo'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1B5E3F),
            AppColors.primary,
            Color(0xFF0E3926),
          ],
        ),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.45),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle warm top highlight for depth
          Positioned(
            top: 4,
            left: 8,
            right: 8,
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.16),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(size * 0.1),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_basket_rounded,
                    color: AppColors.secondary,
                    size: size * 0.35,
                  ),
                  SizedBox(height: size * 0.03),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: size * 0.2,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        height: 1.05,
                      ),
                      children: const [
                        TextSpan(
                          text: 'Oji',
                          style: TextStyle(color: Colors.white),
                        ),
                        TextSpan(
                          text: 'Kart',
                          style: TextStyle(color: Color(0xFFF3C86A)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Vector-rendered Indian national flag (tricolor + 24-spoke Ashoka Chakra)
/// so the country selector stays sharp at every DPI and works offline.
class IndianFlagIcon extends StatelessWidget {
  const IndianFlagIcon({
    super.key,
    this.width = 28,
    this.height = 19,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 0.6,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        size: Size(width, height),
        painter: const _IndianFlagPainter(),
      ),
    );
  }
}

class _IndianFlagPainter extends CustomPainter {
  const _IndianFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stripeHeight = size.height / 3.0;

    final saffronPaint = Paint()..color = const Color(0xFFFF9933);
    final whitePaint = Paint()..color = Colors.white;
    final greenPaint = Paint()..color = const Color(0xFF138808);
    final chakraPaint = Paint()
      ..color = const Color(0xFF000080)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, stripeHeight),
      saffronPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight, size.width, stripeHeight),
      whitePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, stripeHeight * 2, size.width, stripeHeight),
      greenPaint,
    );

    final center = Offset(size.width / 2, size.height / 2);
    final radius = stripeHeight * 0.38;
    canvas.drawCircle(center, radius, chakraPaint);

    // 12 diameter lines (= 24 spokes) of the Ashoka Chakra
    final spokePaint = Paint()
      ..color = const Color(0xFF000080)
      ..strokeWidth = 0.45;
    for (var i = 0; i < 12; i++) {
      final angle = (i * math.pi) / 12.0;
      final dx = math.cos(angle) * radius;
      final dy = math.sin(angle) * radius;
      canvas.drawLine(
        Offset(center.dx - dx, center.dy - dy),
        Offset(center.dx + dx, center.dy + dy),
        spokePaint,
      );
    }

    canvas.drawCircle(
      center,
      0.8,
      Paint()..color = const Color(0xFF000080),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
