import 'dart:async';
import 'dart:math' as math;
import 'package:cartify/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Reusable large circular badge with a wavy/scalloped border and a smooth
/// continuous stroke-path checkmark animation.
class WavySuccessBadge extends StatefulWidget {
  const WavySuccessBadge({
    super.key,
    this.size = 96,
    this.badgeColor = AppColors.success,
    this.secondaryColor = AppColors.primary,
    this.tickColor = Colors.white,
    this.scallopCount = 16,
    this.duration = const Duration(milliseconds: 780),
  });

  final double size;
  final Color badgeColor;
  final Color secondaryColor;
  final Color tickColor;
  final int scallopCount;
  final Duration duration;

  @override
  State<WavySuccessBadge> createState() => _WavySuccessBadgeState();
}

class _WavySuccessBadgeState extends State<WavySuccessBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _tickAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _scaleAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    );
    _tickAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.32, 1.0, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) => Transform.scale(
          scale: _scaleAnim.value.clamp(0.0, 1.15),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _WavyBadgePainter(
                tickProgress: _tickAnim.value,
                badgeColor: widget.badgeColor,
                secondaryColor: widget.secondaryColor,
                tickColor: widget.tickColor,
                scallopCount: widget.scallopCount,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WavyBadgePainter extends CustomPainter {
  _WavyBadgePainter({
    required this.tickProgress,
    required this.badgeColor,
    required this.secondaryColor,
    required this.tickColor,
    required this.scallopCount,
  });

  final double tickProgress;
  final Color badgeColor;
  final Color secondaryColor;
  final Color tickColor;
  final int scallopCount;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) * 0.46;
    final amplitude = outerRadius * 0.085;

    final wavyPath = Path();
    final samples = scallopCount * 10;
    for (int i = 0; i <= samples; i++) {
      final theta = (i / samples) * 2 * math.pi;
      final r = outerRadius + math.sin(theta * scallopCount) * amplitude;
      final point = Offset(
        center.dx + r * math.cos(theta),
        center.dy + r * math.sin(theta),
      );
      if (i == 0) {
        wavyPath.moveTo(point.dx, point.dy);
      } else {
        wavyPath.lineTo(point.dx, point.dy);
      }
    }
    wavyPath.close();

    // Soft outer glow
    canvas.drawShadow(
      wavyPath,
      badgeColor.withValues(alpha: 0.45),
      10,
      false,
    );

    final badgePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [badgeColor, secondaryColor],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));

    canvas.drawPath(wavyPath, badgePaint);

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(wavyPath, borderPaint);

    // Animated stroke-path checkmark (tick)
    if (tickProgress > 0.0) {
      final tickPath = Path()
        ..moveTo(size.width * 0.30, size.height * 0.52)
        ..lineTo(size.width * 0.44, size.height * 0.65)
        ..lineTo(size.width * 0.71, size.height * 0.36);

      final tickPaint = Paint()
        ..color = tickColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(4.5, size.width * 0.075)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      for (final metric in tickPath.computeMetrics()) {
        final extract = metric.extractPath(0, metric.length * tickProgress);
        canvas.drawPath(extract, tickPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WavyBadgePainter oldDelegate) =>
      oldDelegate.tickProgress != tickProgress ||
      oldDelegate.badgeColor != badgeColor ||
      oldDelegate.tickColor != tickColor;
}

class WavyAddToCartSuccessOverlay {
  WavyAddToCartSuccessOverlay._();

  static OverlayEntry? _activeEntry;
  static Timer? _dismissTimer;

  static void dismiss() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _activeEntry?.remove();
    _activeEntry = null;
  }

  static void show(
    BuildContext context, {
    required String productTitle,
    Duration visibleDuration = const Duration(milliseconds: 1400),
  }) {
    dismiss();

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (overlayContext) => _WavyOverlayBanner(title: productTitle),
    );

    _activeEntry = entry;
    overlay.insert(entry);

    _dismissTimer = Timer(visibleDuration, dismiss);
  }
}

class _WavyOverlayBanner extends StatelessWidget {
  const _WavyOverlayBanner({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: Material(
        color: Colors.transparent,
        child: Center(
          child: Container(
            key: const Key('add_to_cart_wavy_overlay'),
            margin: const EdgeInsets.symmetric(horizontal: 36),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface.withValues(alpha: 0.96)
                  : AppColors.surface.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x280F172A),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const WavySuccessBadge(size: 88),
                const SizedBox(height: 14),
                Text(
                  'Added to Cart',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark ? AppColors.darkBody : AppColors.body,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
