import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/products/cart/cart_menu_icon.dart';
import 'package:cartify/features/shop/controllers/brand_store_controller.dart';
import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_theme_resolver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Scroll-choreographed Living Parallax Hero SliverAppBar:
/// - Pinned glass Back, collapsing cross-fade Brand Name/Logo, Search & Cart Bag
/// - 0.3x parallax organic CustomPainter aura + 0.55x hero cluster visual
/// - 64dp elevated brand emblem, expressive 23sp title, tagline & Follow strip
/// - Collapsible inline Search Bar strictly scoped to active brandId
class BrandParallaxHeroSliver extends StatelessWidget {
  const BrandParallaxHeroSliver({
    super.key,
    required this.controller,
    required this.profile,
    required this.labels,
    required this.palette,
    required this.scrollOffsetNotifier,
    required this.cartBagKey,
    required this.cartBounceScale,
  });

  final BrandStoreController controller;
  final BrandProfileModel profile;
  final BrandUiLabels labels;
  final BrandPalette palette;
  final ValueNotifier<double> scrollOffsetNotifier;
  final GlobalKey cartBagKey;
  final Animation<double> cartBounceScale;

  @override
  Widget build(BuildContext context) {
    final topSafe = MediaQuery.paddingOf(context).top;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final logoCachePx = (64 * dpr).round().clamp(96, 256);

    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      expandedHeight: 222.0,
      collapsedHeight: 62.0,
      toolbarHeight: 62.0,
      backgroundColor: palette.heroStart,
      elevation: 0,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            _HeroGlassCircleButton(
              key: const Key('brand_back_btn'),
              icon: Icons.arrow_back_rounded,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ValueListenableBuilder<double>(
                valueListenable: scrollOffsetNotifier,
                builder: (_, offset, _) {
                  final t = ((offset - 105.0) / 55.0).clamp(0.0, 1.0);
                  if (t <= 0.02) return const SizedBox.shrink();
                  return Row(
                    children: [
                      _BrandLogoBox(
                        logoUrl: profile.logoUrl,
                        initials: profile.initials,
                        size: 30,
                        cachePx: (30 * dpr).round().clamp(48, 120),
                        borderColor: Colors.white.withValues(alpha: 0.35 * t),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: t),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      if (profile.isVerified) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.verified_rounded,
                          size: 15,
                          color: Colors.white.withValues(alpha: 0.9 * t),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            _HeroGlassCircleButton(
              key: const Key('brand_search_toggle_btn'),
              icon: Icons.search_rounded,
              tooltip: labels.searchHint,
              onTap: controller.toggleSearchBar,
            ),
            const SizedBox(width: 4),
            ScaleTransition(
              scale: cartBounceScale,
              child: KeyedSubtree(
                key: cartBagKey,
                child: TCartCounterIcon(
                  key: const Key('brand_cart_bag_btn'),
                  circularWrapper: true,
                  circleDiameter: 38,
                  backgroundColor: Colors.white.withValues(alpha: 0.94),
                  borderColor: Colors.white.withValues(alpha: 0.65),
                  badgeBorderColor: Colors.white,
                  iconColor: const Color(0xFF111827),
                  counterBgColor: palette.accent,
                  counterTextColor: palette.onAccent,
                ),
              ),
            ),
          ],
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Base rich multi-stop brand gradient
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [palette.heroStart, palette.heroEnd],
                ),
              ),
            ),

            // 0.3x Parallax organic botanical CustomPainter
            ValueListenableBuilder<double>(
              valueListenable: scrollOffsetNotifier,
              builder: (_, offset, child) {
                return Transform.translate(
                  offset: Offset(0, -(offset * 0.3).clamp(0.0, 48.0)),
                  child: child,
                );
              },
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _HeroOrganicAuraPainter(
                    opacity: palette.patternOpacity,
                  ),
                ),
              ),
            ),

            // 0.55x Parallax translucent cluster visual on trailing edge
            if (profile.heroClusterImageUrl.startsWith('http'))
              Positioned(
                right: -18,
                bottom: 0,
                top: topSafe + 42,
                width: 170,
                child: ValueListenableBuilder<double>(
                  valueListenable: scrollOffsetNotifier,
                  builder: (_, offset, child) {
                    return Transform.translate(
                      offset: Offset(0, -(offset * 0.55).clamp(0.0, 64.0)),
                      child: child,
                    );
                  },
                  child: RepaintBoundary(
                    child: ShaderMask(
                      shaderCallback: (rect) => const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Colors.transparent, Colors.black54],
                      ).createShader(rect),
                      blendMode: BlendMode.dstIn,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(32),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: profile.heroClusterImageUrl,
                          fit: BoxFit.cover,
                          memCacheWidth: (170 * dpr).round().clamp(160, 480),
                          memCacheHeight: (170 * dpr).round().clamp(160, 480),
                          fadeInDuration: Duration.zero,
                          placeholder: (_, _) => const SizedBox.shrink(),
                          errorWidget: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Bottom subtle dark scrim for crisp text legibility
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.06),
                    Colors.black.withValues(alpha: 0.34),
                  ],
                ),
              ),
            ),

            // Foreground Brand Identity + Stats Strip
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _BrandLogoBox(
                        logoUrl: profile.logoUrl,
                        initials: profile.initials,
                        size: 60,
                        cachePx: logoCachePx,
                        borderColor: Colors.white.withValues(alpha: 0.55),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    profile.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                      height: 1.15,
                                    ),
                                  ),
                                ),
                                if (profile.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 18,
                                    color: Color(0xFF93C5FD),
                                  ),
                                ],
                              ],
                            ),
                            if (profile.tagline.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                profile.tagline,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _GlassStatPill(
                        icon: Icons.star_rounded,
                        iconColor: const Color(0xFFFBBF24),
                        text:
                            '${profile.rating.toStringAsFixed(1)} (${profile.formattedRatingCount})',
                      ),
                      if (profile.totalPicksCount > 0)
                        _GlassStatPill(
                          text:
                              '${profile.totalPicksCount} ${labels.picksSuffix}',
                        ),
                      _GlassStatPill(
                        text: '⚡ ${profile.etaMinutes} ${labels.minsSuffix}',
                      ),
                      if (profile.supportsFollow)
                        Obx(() {
                          final following = controller.isFollowing.value;
                          return GestureDetector(
                            key: const Key('brand_follow_btn'),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              controller.toggleFollow();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: following
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                following
                                    ? labels.followingLabel
                                    : labels.followLabel,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: following
                                      ? const Color(0xFF111827)
                                      : Colors.white,
                                ),
                              ),
                            ),
                          );
                        }),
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

/// Inline collapsible search bar scoped strictly to `activeBrandId`.
class BrandInlineSearchBar extends StatelessWidget {
  const BrandInlineSearchBar({
    super.key,
    required this.controller,
    required this.labels,
    required this.palette,
  });

  final BrandStoreController controller;
  final BrandUiLabels labels;
  final BrandPalette palette;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final expanded = controller.isSearchExpanded.value;
      if (!expanded) return const SizedBox.shrink();
      return Container(
        color: palette.cardSurface,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: palette.softSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: palette.hairline, width: 0.9),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.search_rounded, size: 19, color: palette.muted),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const Key('brand_search_input'),
                  controller: controller.searchTextController,
                  focusNode: controller.searchFocusNode,
                  onChanged: controller.onSearchChanged,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: palette.heading,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: labels.searchHint,
                    hintStyle: TextStyle(fontSize: 13, color: palette.muted),
                  ),
                ),
              ),
              IconButton(
                key: const Key('brand_search_clear_btn'),
                onPressed: controller.toggleSearchBar,
                icon: Icon(Icons.close_rounded, size: 18, color: palette.muted),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _HeroGlassCircleButton extends StatelessWidget {
  const _HeroGlassCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Center(
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 0.8,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, size: 19, color: const Color(0xFF111827)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandLogoBox extends StatelessWidget {
  const _BrandLogoBox({
    required this.logoUrl,
    required this.initials,
    required this.size,
    required this.cachePx,
    required this.borderColor,
  });

  final String logoUrl;
  final String initials;
  final double size;
  final int cachePx;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.25),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: logoUrl.startsWith('http')
          ? CachedNetworkImage(
              imageUrl: logoUrl,
              fit: BoxFit.cover,
              memCacheWidth: cachePx,
              memCacheHeight: cachePx,
              fadeInDuration: Duration.zero,
              placeholder: (_, _) => _MonogramFallback(initials: initials),
              errorWidget: (_, _, _) => _MonogramFallback(initials: initials),
            )
          : _MonogramFallback(initials: initials),
    );
  }
}

class _MonogramFallback extends StatelessWidget {
  const _MonogramFallback({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFEDF8F0),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Color(0xFF0C831F),
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

class _GlassStatPill extends StatelessWidget {
  const _GlassStatPill({
    this.icon,
    this.iconColor,
    required this.text,
  });

  final IconData? icon;
  final Color? iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.26),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
          width: 0.7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.5, color: iconColor ?? Colors.white),
            const SizedBox(width: 3),
          ],
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroOrganicAuraPainter extends CustomPainter {
  const _HeroOrganicAuraPainter({required this.opacity});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    final p2 = Paint()
      ..color = Colors.white.withValues(alpha: opacity * 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.24),
      size.width * 0.22,
      p1,
    );
    canvas.drawCircle(
      Offset(size.width * 0.16, size.height * 0.78),
      size.width * 0.16,
      p1,
    );

    final path = Path();
    for (var x = 0.0; x <= size.width; x += 12) {
      final y = size.height * 0.55 +
          math.sin((x / size.width) * math.pi * 2.5) * 14;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, p2);
  }

  @override
  bool shouldRepaint(covariant _HeroOrganicAuraPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
