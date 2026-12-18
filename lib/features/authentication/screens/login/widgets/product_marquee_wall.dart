import 'dart:io' show Platform;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/data/repositories/app_config_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/models/app_config_model.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 4-row infinite 60fps animated product wall driven dynamically by
/// [AppConfigController] / [AppConfigRepository] (zero hardcoded catalog items).
class ProductMarqueeWall extends StatefulWidget {
  const ProductMarqueeWall({
    super.key,
    this.rows,
    this.tileSize = 88.0,
    this.horizontalGap = 12.0,
    this.verticalGap = 12.0,
  });

  final List<List<MarqueeTileConfig>>? rows;
  final double tileSize;
  final double horizontalGap;
  final double verticalGap;

  static const Color tileBackground = Color(0xFFF2F8F9);

  @override
  State<ProductMarqueeWall> createState() => _ProductMarqueeWallState();
}

class _ProductMarqueeWallState extends State<ProductMarqueeWall>
    with TickerProviderStateMixin {
  static const List<Duration> _rowDurations = [
    Duration(seconds: 24),
    Duration(seconds: 28),
    Duration(seconds: 22),
    Duration(seconds: 30),
  ];

  static const List<bool> _rowReverseDirections = [
    false,
    true,
    false,
    true,
  ];

  static const List<double> _rowInitialPhases = [
    0.04,
    0.36,
    0.61,
    0.18,
  ];

  final List<AnimationController> _controllers = [];
  bool _precached = false;

  List<List<MarqueeTileConfig>> _resolveRows() {
    if (widget.rows != null && widget.rows!.isNotEmpty) {
      return widget.rows!;
    }
    if (Get.isRegistered<AppConfigController>()) {
      final cfgRows = AppConfigController.instance.config.value.marqueeRows;
      if (cfgRows.isNotEmpty) return cfgRows;
    }
    return AppConfigRepositoryProvider.create().getCachedSync()?.marqueeRows ??
        const [];
  }

  void _ensureControllerCount(int count) {
    while (_controllers.length < count) {
      final idx = _controllers.length;
      _controllers.add(
        AnimationController(
          vsync: this,
          duration: _rowDurations[idx % _rowDurations.length],
        )..repeat(),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _ensureControllerCount(_resolveRows().length);
    WidgetsBinding.instance.addPostFrameCallback((_) => _precacheImages());
  }

  void _precacheImages() {
    if (!mounted || _precached) return;
    if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) return;
    _precached = true;
    final rows = _resolveRows();
    if (rows.isEmpty) return;
    for (final item in rows.first) {
      if (item.imageUrl.startsWith('http')) {
        precacheImage(CachedNetworkImageProvider(item.imageUrl), context);
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _resolveRows();
    _ensureControllerCount(rows.length);

    return IgnorePointer(
      child: RepaintBoundary(
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (var rowIdx = 0; rowIdx < rows.length; rowIdx++) ...[
                      if (rowIdx > 0) SizedBox(height: widget.verticalGap),
                      _InfiniteMarqueeRow(
                        key: Key('marquee_row_$rowIdx'),
                        items: rows[rowIdx],
                        controller: _controllers[rowIdx],
                        reverse: _rowReverseDirections[
                            rowIdx % _rowReverseDirections.length],
                        initialPhase:
                            _rowInitialPhases[rowIdx % _rowInitialPhases.length],
                        tileSize: widget.tileSize,
                        gap: widget.horizontalGap,
                      ),
                    ],
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 36,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.72),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 118,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.56, 1.0],
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.85),
                        Colors.white,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfiniteMarqueeRow extends StatelessWidget {
  const _InfiniteMarqueeRow({
    super.key,
    required this.items,
    required this.controller,
    required this.reverse,
    required this.initialPhase,
    required this.tileSize,
    required this.gap,
  });

  final List<MarqueeTileConfig> items;
  final AnimationController controller;
  final bool reverse;
  final double initialPhase;
  final double tileSize;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final cycleItems = [...items, ...items];
    final singleCycleWidth = cycleItems.length * (tileSize + gap);

    final staticStrip = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in [...cycleItems, ...cycleItems])
          Padding(
            padding: EdgeInsets.only(right: gap),
            child: _MarqueeProductTile(
              item: item,
              size: tileSize,
            ),
          ),
      ],
    );

    return RepaintBoundary(
      child: SizedBox(
        height: tileSize,
        width: double.infinity,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: 0,
            maxWidth: double.infinity,
            minHeight: tileSize,
            maxHeight: tileSize,
            child: AnimatedBuilder(
              animation: controller,
              child: staticStrip,
              builder: (context, child) {
                final progress = (controller.value + initialPhase) % 1.0;
                final dx = reverse
                    ? -singleCycleWidth + (progress * singleCycleWidth)
                    : -(progress * singleCycleWidth);
                return Transform.translate(
                  offset: Offset(dx, 0),
                  child: child,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MarqueeProductTile extends StatelessWidget {
  const _MarqueeProductTile({
    required this.item,
    required this.size,
  });

  final MarqueeTileConfig item;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ProductMarqueeWall.tileBackground,
        borderRadius: BorderRadius.circular(19),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: CachedNetworkImage(
          imageUrl: item.imageUrl,
          fit: BoxFit.cover,
          memCacheWidth: 200,
          memCacheHeight: 200,
          placeholder: (_, _) => _TileFallbackIcon(item: item),
          errorWidget: (_, _, _) => _TileFallbackIcon(item: item),
        ),
      ),
    );
  }
}

class _TileFallbackIcon extends StatelessWidget {
  const _TileFallbackIcon({required this.item});

  final MarqueeTileConfig item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: item.accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(
          item.fallbackIcon,
          color: item.accentColor,
          size: 32,
        ),
      ),
    );
  }
}
