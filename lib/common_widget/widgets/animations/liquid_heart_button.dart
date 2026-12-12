import 'dart:math' as math;
import 'package:cartify/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Reusable animated heart button that performs a bottom-to-top liquid fill
/// with an oscillating wave crest when toggled.
class LiquidHeartButton extends StatefulWidget {
  const LiquidHeartButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
    this.size = 32,
    this.fillColor = const Color(0xFFE11D48),
    this.outlineColor,
    this.backgroundColor,
  });

  final bool isFavorite;
  final VoidCallback onTap;
  final double size;
  final Color fillColor;
  final Color? outlineColor;
  final Color? backgroundColor;

  @override
  State<LiquidHeartButton> createState() => _LiquidHeartButtonState();
}

class _LiquidHeartButtonState extends State<LiquidHeartButton>
    with TickerProviderStateMixin {
  late final AnimationController _fillController;
  late final AnimationController _waveController;
  late final Animation<double> _fillCurve;

  @override
  void initState() {
    super.initState();
    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
      value: widget.isFavorite ? 1.0 : 0.0,
    );
    _fillCurve = CurvedAnimation(
      parent: _fillController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _fillController.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        _waveController.stop();
      } else if (!_waveController.isAnimating) {
        _waveController.repeat();
      }
    });
  }

  @override
  void didUpdateWidget(covariant LiquidHeartButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite) {
      if (!_waveController.isAnimating) {
        _waveController.repeat();
      }
      if (widget.isFavorite) {
        _fillController.forward();
      } else {
        _fillController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _fillController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = widget.backgroundColor ??
        (isDark
            ? AppColors.darkSurface.withValues(alpha: 0.85)
            : AppColors.surface.withValues(alpha: 0.9));
    final stroke = widget.outlineColor ??
        (isDark ? AppColors.darkHint : const Color(0xFF94A3B8));

    return Material(
      color: bg,
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: widget.onTap,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Padding(
            padding: EdgeInsets.all(widget.size * 0.22),
            child: AnimatedBuilder(
              animation: Listenable.merge([_fillCurve, _waveController]),
              builder: (_, _) => CustomPaint(
                painter: _LiquidHeartPainter(
                  fillProgress: _fillCurve.value,
                  wavePhase: _waveController.value * 2 * math.pi,
                  fillColor: widget.fillColor,
                  outlineColor:
                      _fillCurve.value > 0.55 ? widget.fillColor : stroke,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Path _buildHeartPath(Size size) {
  final w = size.width;
  final h = size.height;
  return Path()
    ..moveTo(w * 0.5, h * 0.90)
    ..cubicTo(w * 0.14, h * 0.68, 0, h * 0.42, 0, h * 0.27)
    ..cubicTo(0, h * 0.10, w * 0.14, 0, w * 0.30, 0)
    ..cubicTo(w * 0.40, 0, w * 0.47, h * 0.06, w * 0.50, h * 0.14)
    ..cubicTo(w * 0.53, h * 0.06, w * 0.60, 0, w * 0.70, 0)
    ..cubicTo(w * 0.86, 0, w, h * 0.10, w, h * 0.27)
    ..cubicTo(w, h * 0.42, w * 0.86, h * 0.68, w * 0.50, h * 0.90)
    ..close();
}

class _LiquidHeartPainter extends CustomPainter {
  _LiquidHeartPainter({
    required this.fillProgress,
    required this.wavePhase,
    required this.fillColor,
    required this.outlineColor,
  });

  final double fillProgress;
  final double wavePhase;
  final Color fillColor;
  final Color outlineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final heartPath = _buildHeartPath(size);

    if (fillProgress > 0.005) {
      canvas.save();
      canvas.clipPath(heartPath);

      final w = size.width;
      final h = size.height;
      final waterY = h * (1.0 - fillProgress);
      final amplitude =
          fillProgress >= 0.98 ? 0.0 : math.min(2.6, h * 0.14);

      final wavePath = Path()..moveTo(0, h);
      wavePath.lineTo(0, waterY);

      const steps = 24;
      for (int i = 0; i <= steps; i++) {
        final x = (i / steps) * w;
        final dy = math.sin((i / steps) * 2 * math.pi + wavePhase) * amplitude;
        wavePath.lineTo(x, waterY + dy);
      }

      wavePath.lineTo(w, h);
      wavePath.close();

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            fillColor,
            fillColor.withValues(alpha: 0.88),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h));

      canvas.drawPath(wavePath, paint);
      canvas.restore();
    }

    final borderPaint = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(heartPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidHeartPainter oldDelegate) =>
      oldDelegate.fillProgress != fillProgress ||
      oldDelegate.wavePhase != wavePhase ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.outlineColor != outlineColor;
}
