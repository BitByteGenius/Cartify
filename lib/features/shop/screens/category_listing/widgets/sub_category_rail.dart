import 'dart:ui' show lerpDouble;

import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:cartify/features/shop/screens/home/widgets/home_showcase_data.dart';
import 'package:flutter/material.dart';

/// Left-hand vertical Sub-Category rail with a single, continuously
/// scroll-synced rounded green vertical indicator bar overlaid along the
/// right divider edge.
///
/// Uses [ValueNotifier] + [Transform.translate] inside a [RepaintBoundary]
/// so product-pane scrolling and rail scrolling never rebuild sub-category tiles.
class SubCategoryRail extends StatefulWidget {
  const SubCategoryRail({
    super.key,
    required this.subCategories,
    required this.selectedSubCategoryId,
    required this.productScrollController,
    required this.onSelectSubCategory,
    this.width = 74.0,
    this.activeColor = const Color(0xFF0C831F),
    this.railScrollController,
  });

  final List<SubCategoryModel> subCategories;
  final String selectedSubCategoryId;
  final ScrollController productScrollController;
  final Future<void> Function(String subCategoryId) onSelectSubCategory;
  final double width;
  final Color activeColor;
  final ScrollController? railScrollController;

  @override
  State<SubCategoryRail> createState() => _SubCategoryRailState();
}

class _SubCategoryRailState extends State<SubCategoryRail>
    with SingleTickerProviderStateMixin {
  static const double _railTopPadding = 8.0;
  static const double _barInset = 8.0;
  static const double _baseTileExtent = 102.0;

  late final ScrollController _railScrollController;
  late final bool _ownsRailController;
  late final AnimationController _tapAnimController;

  final ValueNotifier<double> _barTopNotifier = ValueNotifier<double>(16.0);
  final ValueNotifier<int> _highlightedIndexNotifier = ValueNotifier<int>(0);

  double _tileExtent = _baseTileExtent;
  double _virtualIndex = 0.0;
  int _anchorIndex = 0;
  bool _programmaticProductJump = false;
  bool _railUserScrolling = false;
  double _animFromIndex = 0.0;
  double _animToIndex = 0.0;
  bool _postFrameScheduled = false;

  @override
  void initState() {
    super.initState();
    _ownsRailController = widget.railScrollController == null;
    _railScrollController = widget.railScrollController ?? ScrollController();

    _tapAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 270),
    )..addListener(_onTapAnimTick);

    _syncAnchorFromSelected(animate: false);
    widget.productScrollController.addListener(_onProductScroll);
    _railScrollController.addListener(_onRailScroll);

    _schedulePostFrameSync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scale = MediaQuery.textScalerOf(context).scale(1.0);
    final nextExtent = scale > 1.0
        ? (_baseTileExtent + (scale - 1.0) * 24.0).ceilToDouble()
        : _baseTileExtent;
    if ((nextExtent - _tileExtent).abs() > 0.5) {
      _tileExtent = nextExtent;
      _updateBarTopNotifier();
    }
    _schedulePostFrameSync();
  }

  @override
  void didUpdateWidget(covariant SubCategoryRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(
      oldWidget.productScrollController,
      widget.productScrollController,
    )) {
      oldWidget.productScrollController.removeListener(_onProductScroll);
      widget.productScrollController.addListener(_onProductScroll);
    }

    final listChanged =
        oldWidget.subCategories.length != widget.subCategories.length ||
        !_sameSubCategoryIds(oldWidget.subCategories, widget.subCategories);
    final selectionChanged =
        oldWidget.selectedSubCategoryId != widget.selectedSubCategoryId;

    if (listChanged || selectionChanged) {
      _syncAnchorFromSelected(animate: selectionChanged && !listChanged);
      _schedulePostFrameSync();
    }
  }

  bool _sameSubCategoryIds(List<SubCategoryModel> a, List<SubCategoryModel> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  void _schedulePostFrameSync() {
    if (_postFrameScheduled) return;
    _postFrameScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _postFrameScheduled = false;
      if (!mounted) return;
      _updateBarTopNotifier();
    });
  }

  void _syncAnchorFromSelected({required bool animate}) {
    final subs = widget.subCategories;
    if (subs.isEmpty) {
      _anchorIndex = 0;
      _virtualIndex = 0.0;
      _highlightedIndexNotifier.value = 0;
      _updateBarTopNotifier();
      return;
    }

    final found = subs.indexWhere(
      (s) => s.id == widget.selectedSubCategoryId,
    );
    final target = found >= 0 ? found : 0;
    _anchorIndex = target;

    if (animate) {
      _animateToVirtualIndex(target.toDouble());
    } else {
      _tapAnimController.stop();
      _virtualIndex = target.toDouble();
      _highlightedIndexNotifier.value = target;
      _updateBarTopNotifier();
    }
  }

  void _animateToVirtualIndex(double targetIndex) {
    final maxIdx =
        widget.subCategories.isEmpty ? 0.0 : (widget.subCategories.length - 1).toDouble();
    final clamped = targetIndex.clamp(0.0, maxIdx);
    _animFromIndex = _virtualIndex.clamp(0.0, maxIdx);
    _animToIndex = clamped;
    _highlightedIndexNotifier.value = clamped.round().clamp(
      0,
      widget.subCategories.isEmpty ? 0 : widget.subCategories.length - 1,
    );
    _tapAnimController.forward(from: 0.0);
  }

  void _onTapAnimTick() {
    final t = Curves.easeOutCubic.transform(_tapAnimController.value);
    _virtualIndex = lerpDouble(_animFromIndex, _animToIndex, t) ?? _animToIndex;
    _updateBarTopNotifier();
  }

  void _onProductScroll() {
    if (!mounted || _programmaticProductJump || _tapAnimController.isAnimating) {
      return;
    }
    final subs = widget.subCategories;
    if (subs.length <= 1 || !widget.productScrollController.hasClients) {
      return;
    }

    final pos = widget.productScrollController.position;
    final maxExtent = pos.maxScrollExtent;
    if (!maxExtent.isFinite || maxExtent <= 0.0) {
      return;
    }

    final progress = (pos.pixels / maxExtent).clamp(0.0, 1.0);
    final maxIdx = subs.length - 1;
    final anchor = _anchorIndex.clamp(0, maxIdx);

    // Continuously glide from current anchor sub-category across the remaining
    // rail range (when anchor == 0, traverses the full 0 -> N-1 rail cleanly).
    final nextVirtual = anchor < maxIdx
        ? anchor + progress * (maxIdx - anchor)
        : anchor.toDouble();

    _virtualIndex = nextVirtual.clamp(0.0, maxIdx.toDouble());
    _updateBarTopNotifier();

    final nextHighlight = _virtualIndex.round().clamp(0, maxIdx);
    if (_highlightedIndexNotifier.value != nextHighlight) {
      _highlightedIndexNotifier.value = nextHighlight;
      _ensureTileVisibleInRail(nextHighlight);
    }
  }

  void _onRailScroll() {
    if (!mounted) return;
    _updateBarTopNotifier();
  }

  void _updateBarTopNotifier() {
    final subs = widget.subCategories;
    if (subs.isEmpty) {
      _barTopNotifier.value = 0.0;
      return;
    }

    final maxIdx = (subs.length - 1).toDouble();
    final safeVirtual =
        _virtualIndex.isFinite ? _virtualIndex.clamp(0.0, maxIdx) : 0.0;

    final minContentTop = _railTopPadding + _barInset;
    final maxContentTop = _railTopPadding + maxIdx * _tileExtent + _barInset;
    final contentTop =
        (_railTopPadding + safeVirtual * _tileExtent + _barInset)
            .clamp(minContentTop, maxContentTop);

    final railOffset = _railScrollController.hasClients
        ? _railScrollController.offset
        : 0.0;
    final viewportTop = contentTop - (railOffset.isFinite ? railOffset : 0.0);

    if (viewportTop.isFinite && (_barTopNotifier.value - viewportTop).abs() > 0.05) {
      _barTopNotifier.value = viewportTop;
    }
  }

  void _ensureTileVisibleInRail(int index) {
    if (_railUserScrolling || !_railScrollController.hasClients) return;
    final pos = _railScrollController.position;
    if (!pos.hasViewportDimension || pos.maxScrollExtent <= 0) return;

    final tileTop = _railTopPadding + index * _tileExtent;
    final tileBottom = tileTop + _tileExtent;
    final viewTop = pos.pixels;
    final viewBottom = viewTop + pos.viewportDimension;

    double? targetOffset;
    if (tileTop < viewTop + 12.0) {
      targetOffset = (tileTop - 12.0).clamp(0.0, pos.maxScrollExtent);
    } else if (tileBottom > viewBottom - 12.0) {
      targetOffset =
          (tileBottom - pos.viewportDimension + 12.0).clamp(0.0, pos.maxScrollExtent);
    }

    if (targetOffset != null && (targetOffset - viewTop).abs() > 2.0) {
      _railScrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _handleTileTap(int index, SubCategoryModel sub) async {
    _anchorIndex = index;
    _animateToVirtualIndex(index.toDouble());
    _ensureTileVisibleInRail(index);

    _programmaticProductJump = true;
    try {
      if (widget.productScrollController.hasClients &&
          widget.productScrollController.offset > 0.5) {
        await widget.productScrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
      await widget.onSelectSubCategory(sub.id);
    } finally {
      _programmaticProductJump = false;
    }
  }

  @override
  void dispose() {
    widget.productScrollController.removeListener(_onProductScroll);
    _railScrollController.removeListener(_onRailScroll);
    if (_ownsRailController) {
      _railScrollController.dispose();
    }
    _tapAnimController.dispose();
    _barTopNotifier.dispose();
    _highlightedIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subs = widget.subCategories;
    final barHeight = (_tileExtent - _barInset * 2).clamp(24.0, _tileExtent);

    return Container(
      width: widget.width,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Color(0xFFECEEF2), width: 1),
        ),
      ),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification &&
              notification.dragDetails != null) {
            _railUserScrolling = true;
          } else if (notification is ScrollEndNotification) {
            _railUserScrolling = false;
          }
          return false;
        },
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            ListView.builder(
              key: const Key('subcat_rail_list'),
              controller: _railScrollController,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(vertical: _railTopPadding),
              itemExtent: _tileExtent,
              itemCount: subs.length,
              itemBuilder: (_, idx) {
                final sub = subs[idx];
                return ValueListenableBuilder<int>(
                  valueListenable: _highlightedIndexNotifier,
                  builder: (_, activeIdx, _) {
                    final selected = idx == activeIdx;
                    return _SubCategoryRailTile(
                      key: Key('subcat_rail_${sub.id}'),
                      subCategory: sub,
                      selected: selected,
                      activeColor: widget.activeColor,
                      onTap: () => _handleTileTap(idx, sub),
                    );
                  },
                );
              },
            ),
            if (subs.isNotEmpty)
              Positioned(
                right: 0,
                top: 0,
                child: ValueListenableBuilder<double>(
                  valueListenable: _barTopNotifier,
                  builder: (_, barTop, child) => Transform.translate(
                    offset: Offset(0, barTop),
                    child: child,
                  ),
                  child: RepaintBoundary(
                    child: Container(
                      key: const Key('subcat_rail_active_indicator'),
                      width: 3.5,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: widget.activeColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SubCategoryRailTile extends StatelessWidget {
  const _SubCategoryRailTile({
    super.key,
    required this.subCategory,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final SubCategoryModel subCategory;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        color: selected ? const Color(0xFFF7FCF8) : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF3F4F6),
                border: selected
                    ? Border.all(
                        color: activeColor.withValues(alpha: 0.35),
                        width: 1.2,
                      )
                    : null,
              ),
              child: ClipOval(
                child: ShowcaseCachedImage(
                  imageUrl: subCategory.imageUrl,
                  fallbackIcon: subCategory.fallbackIcon,
                  fit: BoxFit.cover,
                  memCacheWidth: 160,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subCategory.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color:
                    selected ? const Color(0xFF111827) : const Color(0xFF4B5563),
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
