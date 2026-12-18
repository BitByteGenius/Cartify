import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Full-width 1:1 responsive gallery with non-overlapping bottom pagination dots,
/// API hero badge, FSSAI diet emblem, double-tap wishlist trigger, external mini
/// thumbnail strip below the hero frame, and full-screen pinch-zoom lightbox.
class PdpHeroMediaGallery extends StatefulWidget {
  const PdpHeroMediaGallery({
    super.key,
    required this.mediaItems,
    required this.dietType,
    required this.heroBadgeText,
    required this.activeIndexNotifier,
    required this.onDoubleTapWishlist,
  });

  final List<ProductMediaItem> mediaItems;
  final ProductDietType dietType;
  final String heroBadgeText;
  final ValueNotifier<int> activeIndexNotifier;
  final VoidCallback onDoubleTapWishlist;

  @override
  State<PdpHeroMediaGallery> createState() => _PdpHeroMediaGalleryState();
}

class _PdpHeroMediaGalleryState extends State<PdpHeroMediaGallery> {
  late final PageController _pageController;
  final Set<String> _precachedUrls = <String>{};

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.activeIndexNotifier.value,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheAdjacent(widget.activeIndexNotifier.value);
  }

  @override
  void didUpdateWidget(covariant PdpHeroMediaGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mediaItems != widget.mediaItems) {
      _precacheAdjacent(widget.activeIndexNotifier.value);
      if (_pageController.hasClients &&
          widget.activeIndexNotifier.value < widget.mediaItems.length) {
        _pageController.jumpToPage(widget.activeIndexNotifier.value);
      }
    }
  }

  void _precacheAdjacent(int currentIndex) {
    if (!mounted || widget.mediaItems.isEmpty) return;
    final indices = <int>{
      currentIndex.clamp(0, widget.mediaItems.length - 1),
      if (currentIndex + 1 < widget.mediaItems.length) currentIndex + 1,
    };
    for (final idx in indices) {
      final url = widget.mediaItems[idx].url;
      if (url.startsWith('http') && _precachedUrls.add(url)) {
        precacheImage(CachedNetworkImageProvider(url), context);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openLightbox(BuildContext context, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _PdpMediaLightbox(
          mediaItems: widget.mediaItems,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final items = widget.mediaItems;
    final topSafe = MediaQuery.paddingOf(context).top;
    final screenW = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final heroWidth = (screenW - 24).clamp(240.0, 600.0);
    final heroHeight = (screenW * 0.68).clamp(220.0, 290.0);
    final cacheW = (heroWidth * dpr).round().clamp(320, 1280);
    final cacheH = (heroHeight * dpr).round().clamp(280, 960);
    final thumbCachePx = (56 * dpr).round().clamp(96, 224);

    return ColoredBox(
      color: tokens.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Clean rounded Hero Media Card seated neatly below top bar buttons
          Padding(
            padding: EdgeInsets.fromLTRB(12, topSafe + 56, 12, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: double.infinity,
                height: heroHeight,
                decoration: BoxDecoration(
                  color: tokens.softSurface,
                  border: Border.all(color: tokens.hairline, width: 0.7),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RepaintBoundary(
                      child: GestureDetector(
                        onDoubleTap: () {
                          HapticFeedback.lightImpact();
                          widget.onDoubleTapWishlist();
                        },
                        child: PageView.builder(
                          key: const Key('pdp_hero_pageview'),
                          controller: _pageController,
                          physics: const BouncingScrollPhysics(),
                          itemCount: items.isNotEmpty ? items.length : 1,
                          onPageChanged: (idx) {
                            widget.activeIndexNotifier.value = idx;
                            _precacheAdjacent(idx);
                          },
                          itemBuilder: (context, idx) {
                            final item = items.isNotEmpty
                                ? items[idx]
                                : const ProductMediaItem(url: '');
                            return GestureDetector(
                              onTap: items.isNotEmpty
                                  ? () => _openLightbox(context, idx)
                                  : null,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  18,
                                  16,
                                  36,
                                ),
                                child: _GalleryImageView(
                                  url: item.url,
                                  cacheWidth: cacheW,
                                  cacheHeight: cacheH,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // Top-left unified theme discount badge
                    if (widget.heroBadgeText.isNotEmpty)
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.discountBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.heroBadgeText,
                            style: TextStyle(
                              color: tokens.discountText,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Bottom-left crisp FSSAI diet emblem (inside ClipRRect bounds)
                    if (widget.dietType != ProductDietType.none)
                      Positioned(
                        left: 12,
                        bottom: 12,
                        child: PdpDietBadge(
                          dietType: widget.dietType,
                          size: 18,
                        ),
                      ),

                    // Bottom-center crisp pagination dots
                    if (items.length > 1)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 12,
                        child: Center(
                          child: ValueListenableBuilder<int>(
                            valueListenable: widget.activeIndexNotifier,
                            builder: (_, activeIdx, _) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.surface.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: tokens.hairline,
                                  width: 0.6,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < items.length; i++)
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      width: i == activeIdx ? 14 : 6,
                                      height: 6,
                                      margin: EdgeInsets.only(
                                        right: i < items.length - 1 ? 4 : 0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: i == activeIdx
                                            ? tokens.emerald
                                            : tokens.muted
                                                .withValues(alpha: 0.4),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Bottom-right counter & media label pill (inside ClipRRect bounds)
                    if (items.isNotEmpty)
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: ValueListenableBuilder<int>(
                          valueListenable: widget.activeIndexNotifier,
                          builder: (_, activeIdx, _) {
                            final safeIdx =
                                activeIdx.clamp(0, items.length - 1);
                            final label = items[safeIdx].label;
                            final text = label.isNotEmpty
                                ? '${safeIdx + 1}/${items.length} • $label'
                                : '${safeIdx + 1}/${items.length}';
                            return GestureDetector(
                              onTap: () => _openLightbox(context, safeIdx),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.64),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  text,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Separate Mini Thumbnail Strip cleanly BELOW the hero frame
          if (items.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
              child: RepaintBoundary(
                child: SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      return ValueListenableBuilder<int>(
                        valueListenable: widget.activeIndexNotifier,
                        builder: (_, activeIdx, _) {
                          final selected = idx == activeIdx;
                          return GestureDetector(
                            key: Key('pdp_thumb_$idx'),
                            onTap: () {
                              widget.activeIndexNotifier.value = idx;
                              _pageController.animateToPage(
                                idx,
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 56,
                              height: 56,
                              padding: const EdgeInsets.all(2.5),
                              decoration: BoxDecoration(
                                color: tokens.softSurface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? tokens.emerald
                                      : tokens.hairline,
                                  width: selected ? 1.5 : 0.8,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(9),
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 160),
                                  opacity: selected ? 1.0 : 0.65,
                                  child: _GalleryImageView(
                                    url: items[idx].url,
                                    cacheWidth: thumbCachePx,
                                    cacheHeight: thumbCachePx,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GalleryImageView extends StatelessWidget {
  const _GalleryImageView({
    required this.url,
    required this.cacheWidth,
    required this.cacheHeight,
    this.fit = BoxFit.contain,
  });

  final String url;
  final int cacheWidth;
  final int cacheHeight;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    if (url.isEmpty) {
      return Icon(
        Icons.shopping_bag_outlined,
        size: 52,
        color: tokens.muted,
      );
    }
    if (url.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        memCacheWidth: cacheWidth,
        memCacheHeight: cacheHeight,
        fadeInDuration: Duration.zero,
        placeholder: (_, _) => ColoredBox(color: tokens.softSurface),
        errorWidget: (_, _, _) => Icon(
          Icons.shopping_bag_outlined,
          size: 46,
          color: tokens.muted,
        ),
      );
    }
    return Image.asset(url, fit: fit, gaplessPlayback: true);
  }
}

class _PdpMediaLightbox extends StatefulWidget {
  const _PdpMediaLightbox({
    required this.mediaItems,
    required this.initialIndex,
  });

  final List<ProductMediaItem> mediaItems;
  final int initialIndex;

  @override
  State<_PdpMediaLightbox> createState() => _PdpMediaLightboxState();
}

class _PdpMediaLightboxState extends State<_PdpMediaLightbox> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.mediaItems[_currentIndex].label.isNotEmpty
              ? widget.mediaItems[_currentIndex].label
              : '${_currentIndex + 1} / ${widget.mediaItems.length}',
          style: const TextStyle(fontSize: 15, color: Colors.white),
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.mediaItems.length,
        onPageChanged: (idx) => setState(() => _currentIndex = idx),
        itemBuilder: (_, idx) {
          final url = widget.mediaItems[idx].url;
          return Center(
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.0,
              child: url.startsWith('http')
                  ? CachedNetworkImage(imageUrl: url, fit: BoxFit.contain)
                  : Image.asset(url, fit: BoxFit.contain),
            ),
          );
        },
      ),
    );
  }
}
