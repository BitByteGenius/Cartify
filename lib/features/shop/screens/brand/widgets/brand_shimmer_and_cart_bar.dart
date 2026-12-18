import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/products/cart/floating_view_cart_capsule.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_theme_resolver.dart';
import 'package:flutter/material.dart';

/// Layout-matched shimmer skeleton for BrandScreen hero, aisles & 2-col grid.
class BrandShimmerSkeleton extends StatelessWidget {
  const BrandShimmerSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    return RepaintBoundary(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TShimmerEffect(width: screenW, height: 222, radius: 0),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: const [
                  TShimmerEffect(width: 78, height: 38, radius: 20),
                  SizedBox(width: 8),
                  TShimmerEffect(width: 112, height: 38, radius: 20),
                  SizedBox(width: 8),
                  TShimmerEffect(width: 100, height: 38, radius: 20),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: const [
                  TShimmerEffect(
                    width: double.infinity,
                    height: 138,
                    radius: 18,
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TShimmerEffect(
                          width: double.infinity,
                          height: 230,
                          radius: 16,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: TShimmerEffect(
                          width: double.infinity,
                          height: 230,
                          radius: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Unified docked floating `View Cart ->` capsule above SafeArea(top: false).
class BrandFloatingViewCartBar extends StatelessWidget {
  const BrandFloatingViewCartBar({
    super.key,
    required this.labels,
    required this.palette,
    required this.currencySymbol,
  });

  final BrandUiLabels labels;
  final BrandPalette palette;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    return const FloatingViewCartCapsule(
      pillKey: Key('brand_floating_view_cart'),
      includeBottomSafeArea: true,
      bottomPadding: 10,
    );
  }
}

/// Smooth compositor-only Bézier arc `OverlayEntry` launching a lightweight
/// flying dot/mini-thumb from [sourceKey] to [targetKey], cleanly auto-removed.
class BrandFlyingToCartRunner {
  BrandFlyingToCartRunner._();

  static OverlayEntry? launch({
    required BuildContext context,
    required TickerProvider vsync,
    required GlobalKey sourceKey,
    required GlobalKey targetKey,
    required Color accentColor,
    required String imageUrl,
    required VoidCallback onArrive,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final srcBox = sourceKey.currentContext?.findRenderObject() as RenderBox?;
    final dstBox = targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlay == null || srcBox == null || dstBox == null) {
      onArrive();
      return null;
    }

    final srcCenter =
        srcBox.localToGlobal(srcBox.size.center(Offset.zero));
    final dstCenter =
        dstBox.localToGlobal(dstBox.size.center(Offset.zero));

    final ctrl = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 420),
    );
    final curved = CurvedAnimation(
      parent: ctrl,
      curve: Curves.easeInOutCubic,
    );

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => AnimatedBuilder(
        animation: curved,
        builder: (_, child) {
          final t = curved.value;
          final ctrlPoint = Offset(
            (srcCenter.dx + dstCenter.dx) / 2,
            math.min(srcCenter.dy, dstCenter.dy) - 90,
          );
          final pos = _quadBezier(srcCenter, ctrlPoint, dstCenter, t);
          final scale = 1.0 - (0.45 * t);
          return Positioned(
            left: pos.dx - 14,
            top: pos.dy - 14,
            child: IgnorePointer(
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            ),
          );
        },
        child: RepaintBoundary(
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 8,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: imageUrl.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    memCacheWidth: 56,
                    memCacheHeight: 56,
                    fadeInDuration: Duration.zero,
                    errorWidget: (_, _, _) => const SizedBox.shrink(),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    ctrl.forward().whenComplete(() {
      try {
        entry.remove();
      } catch (_) {}
      ctrl.dispose();
      onArrive();
    });
    return entry;
  }

  static Offset _quadBezier(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1.0 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }
}
