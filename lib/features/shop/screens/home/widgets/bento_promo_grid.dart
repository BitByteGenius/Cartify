import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/features/shop/models/home_promo_models.dart';
import 'package:flutter/material.dart';

/// Asymmetric 2-column Bento promotional banner grid:
/// - Left (~48% width, full height): Hero deal card (`Get 70% OFF`)
/// - Right (~52% width, 2 stacked horizontal cards): Free Delivery + 99 Store
class BentoPromoGrid extends StatelessWidget {
  const BentoPromoGrid({
    super.key,
    required this.banners,
    required this.onBannerTap,
    this.horizontalPadding = 14.0,
    this.gridSpacing = 10.0,
  });

  final List<PromoBannerModel> banners;
  final ValueChanged<PromoBannerModel> onBannerTap;
  final double horizontalPadding;
  final double gridSpacing;

  PromoBannerModel? _findSlot(PromoBannerSlot slot, int fallbackIndex) {
    for (final b in banners) {
      if (b.slot == slot) return b;
    }
    if (fallbackIndex < banners.length) return banners[fallbackIndex];
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) {
      return const SizedBox.shrink();
    }

    final leftBanner = _findSlot(PromoBannerSlot.leftLarge, 0);
    final rightTopBanner = _findSlot(PromoBannerSlot.rightTop, 1);
    final rightBottomBanner = _findSlot(PromoBannerSlot.rightBottom, 2);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final gridHeight = (availableWidth * 0.51).clamp(186.0, 224.0);

        return Padding(
          key: const Key('bento_promo_grid'),
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: SizedBox(
            height: gridHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (leftBanner != null)
                  Expanded(
                    flex: 48,
                    child: _LeftLargeBentoCard(
                      banner: leftBanner,
                      gridHeight: gridHeight,
                      onTap: () => onBannerTap(leftBanner),
                    ),
                  ),
                if (leftBanner != null &&
                    (rightTopBanner != null || rightBottomBanner != null))
                  SizedBox(width: gridSpacing),
                if (rightTopBanner != null || rightBottomBanner != null)
                  Expanded(
                    flex: 52,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (rightTopBanner != null)
                          Expanded(
                            child: _RightHorizontalBentoCard(
                              banner: rightTopBanner,
                              onTap: () => onBannerTap(rightTopBanner),
                            ),
                          ),
                        if (rightTopBanner != null && rightBottomBanner != null)
                          SizedBox(height: gridSpacing),
                        if (rightBottomBanner != null)
                          Expanded(
                            child: _RightHorizontalBentoCard(
                              banner: rightBottomBanner,
                              onTap: () => onBannerTap(rightBottomBanner),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PressableBentoCard extends StatefulWidget {
  const _PressableBentoCard({
    super.key,
    required this.backgroundColor,
    required this.onTap,
    required this.child,
  });

  final Color backgroundColor;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_PressableBentoCard> createState() => _PressableBentoCardState();
}

class _PressableBentoCardState extends State<_PressableBentoCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Material(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          splashColor: Colors.white.withValues(alpha: 0.14),
          highlightColor: Colors.white.withValues(alpha: 0.06),
          child: widget.child,
        ),
      ),
    );
  }
}

class _LeftLargeBentoCard extends StatelessWidget {
  const _LeftLargeBentoCard({
    required this.banner,
    required this.gridHeight,
    required this.onTap,
  });

  final PromoBannerModel banner;
  final double gridHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imageDiameter = (gridHeight * 0.66).clamp(112.0, 146.0);

    return _PressableBentoCard(
      key: Key('bento_card_${banner.id}'),
      backgroundColor: banner.backgroundColor,
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Bottom-right anchored food/product visual
          Positioned(
            right: -imageDiameter * 0.10,
            bottom: -imageDiameter * 0.16,
            child: _PromoArtwork(
              imageUrl: banner.imageUrl,
              fallbackIconKey: banner.fallbackIconKey,
              isTransparentAsset: banner.isTransparentAsset,
              size: imageDiameter,
            ),
          ),
          // Subtle readability gradient behind top-left copy
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: gridHeight * 0.48,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      banner.backgroundColor.withValues(alpha: 0.94),
                      banner.backgroundColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Top-left bold headline + subtitle
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 15, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    banner.title,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 20.5,
                      fontWeight: FontWeight.w800,
                      color: banner.titleColor,
                      height: 1.15,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  banner.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w400,
                    color: banner.subtitleColor,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RightHorizontalBentoCard extends StatelessWidget {
  const _RightHorizontalBentoCard({
    required this.banner,
    required this.onTap,
  });

  final PromoBannerModel banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _PressableBentoCard(
      key: Key('bento_card_${banner.id}'),
      backgroundColor: banner.backgroundColor,
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardHeight = constraints.maxHeight;
          final artworkSize = (cardHeight * 0.78).clamp(56.0, 74.0);
          final rightTextReserve = (artworkSize * 0.94).clamp(58.0, 76.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              // Right-anchored artwork / 3D badge with slight edge bleed
              Positioned(
                right: -artworkSize * 0.12,
                bottom: -artworkSize * 0.04,
                top: 0,
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: _PromoArtwork(
                    imageUrl: banner.imageUrl,
                    fallbackIconKey: banner.fallbackIconKey,
                    isTransparentAsset: banner.isTransparentAsset,
                    size: artworkSize,
                  ),
                ),
              ),
              // Left copy column
              Padding(
                padding: EdgeInsets.fromLTRB(12, 10, rightTextReserve, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeadline(),
                    const SizedBox(height: 3),
                    _buildSubtitle(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeadline() {
    final badge = banner.badgeHighlightText;
    if (badge != null &&
        badge.isNotEmpty &&
        banner.title.toLowerCase().startsWith(badge.toLowerCase())) {
      final remainder = banner.title.substring(badge.length).trimLeft();
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Transform.rotate(
              angle: -0.06,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: banner.titleColor,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: banner.backgroundColor,
                    height: 1.05,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),
            if (remainder.isNotEmpty) ...[
              const SizedBox(width: 5),
              Text(
                remainder,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  color: banner.titleColor,
                  height: 1.1,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        banner.title,
        maxLines: 1,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 16.5,
          fontWeight: FontWeight.w800,
          color: banner.titleColor,
          height: 1.15,
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    final accent = banner.brandAccentText;
    if (accent != null &&
        accent.isNotEmpty &&
        banner.subtitle.contains(accent)) {
      final idx = banner.subtitle.indexOf(accent);
      final before = banner.subtitle.substring(0, idx);
      final after = banner.subtitle.substring(idx + accent.length);
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: RichText(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: banner.subtitleColor,
              height: 1.2,
            ),
            children: [
              TextSpan(text: before),
              TextSpan(
                text: accent,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              TextSpan(text: after),
            ],
          ),
        ),
      );
    }

    return Text(
      banner.subtitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: banner.subtitleColor,
        height: 1.2,
      ),
    );
  }
}

class _PromoArtwork extends StatelessWidget {
  const _PromoArtwork({
    required this.imageUrl,
    required this.fallbackIconKey,
    required this.isTransparentAsset,
    required this.size,
  });

  final String imageUrl;
  final String fallbackIconKey;
  final bool isTransparentAsset;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _buildFallbackGraphic();
    }

    final Widget imageWidget = imageUrl.startsWith('http')
        ? CachedNetworkImage(
            imageUrl: imageUrl,
            fit: isTransparentAsset ? BoxFit.contain : BoxFit.cover,
            memCacheWidth: (size * 2.5).toInt(),
            fadeInDuration: const Duration(milliseconds: 160),
            placeholder: (_, _) => _buildFallbackGraphic(),
            errorWidget: (_, _, _) => _buildFallbackGraphic(),
          )
        : Image.asset(
            imageUrl,
            fit: isTransparentAsset ? BoxFit.contain : BoxFit.cover,
            errorBuilder: (_, _, _) => _buildFallbackGraphic(),
          );

    if (isTransparentAsset) {
      return SizedBox(
        width: size,
        height: size,
        child: imageWidget,
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(-2, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Transform.scale(
          scale: 1.24,
          child: imageWidget,
        ),
      ),
    );
  }

  Widget _buildFallbackGraphic() {
    if (fallbackIconKey == 'delivery_badge') {
      return _FreeDelivery3DBadge(size: size);
    }
    if (fallbackIconKey == 'store_99') {
      return _DealFallbackCircle(
        size: size,
        icon: Icons.lunch_dining_rounded,
        startColor: const Color(0xFFFF8C2B),
        endColor: const Color(0xFFD9480F),
      );
    }
    return _DealFallbackCircle(
      size: size,
      icon: Icons.ramen_dining_rounded,
      startColor: const Color(0xFFFFB703),
      endColor: const Color(0xFFE85D04),
    );
  }
}

/// Crisp 3D-styled orange/amber circular arrow badge for Free Delivery card.
class _FreeDelivery3DBadge extends StatelessWidget {
  const _FreeDelivery3DBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final badgeSize = size * 0.92;
    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Container(
          width: badgeSize,
          height: badgeSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFF9F1C),
                Color(0xFFFF6B00),
                Color(0xFFD9480F),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(-2, 4),
              ),
              BoxShadow(
                color: const Color(0xFFFFD166).withValues(alpha: 0.35),
                blurRadius: 6,
                offset: const Offset(-1, -1),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: badgeSize * 0.44,
              height: badgeSize * 0.44,
              decoration: const BoxDecoration(
                color: Color(0xFF96093E),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.bolt_rounded,
                color: const Color(0xFFFFE135),
                size: badgeSize * 0.28,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DealFallbackCircle extends StatelessWidget {
  const _DealFallbackCircle({
    required this.size,
    required this.icon,
    required this.startColor,
    required this.endColor,
  });

  final double size;
  final IconData icon;
  final Color startColor;
  final Color endColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startColor, endColor],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.26),
            blurRadius: 10,
            offset: const Offset(-2, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          icon,
          size: size * 0.46,
          color: Colors.white.withValues(alpha: 0.94),
        ),
      ),
    );
  }
}
