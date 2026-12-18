import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_theme_resolver.dart';
import 'package:flutter/material.dart';

/// Slim, seamless kinetic marquee ticker (`28dp`–`30dp`) using compositor-only
/// [Transform.translate] wrapped in [RepaintBoundary].
class BrandMarqueeTicker extends StatefulWidget {
  const BrandMarqueeTicker({
    super.key,
    required this.items,
    required this.palette,
    this.onItemTap,
  });

  final List<BrandMarqueeItem> items;
  final BrandPalette palette;
  final ValueChanged<BrandMarqueeItem>? onItemTap;

  @override
  State<BrandMarqueeTicker> createState() => _BrandMarqueeTickerState();
}

class _BrandMarqueeTickerState extends State<BrandMarqueeTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnims = MediaQuery.disableAnimationsOf(context);
    if (disableAnims) {
      _animController.stop();
    } else if (!_animController.isAnimating) {
      _animController.repeat();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final joined = widget.items.map((e) => e.text).join('     ');

    return RepaintBoundary(
      child: GestureDetector(
        onTap: widget.onItemTap != null
            ? () => widget.onItemTap!(widget.items.first)
            : null,
        child: Container(
          height: 30,
          width: double.infinity,
          decoration: BoxDecoration(color: widget.palette.marqueeBg),
          clipBehavior: Clip.hardEdge,
          alignment: Alignment.centerLeft,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth.clamp(240.0, 900.0);
              return AnimatedBuilder(
                animation: _animController,
                builder: (_, child) {
                  final dx = -_animController.value * width;
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: child,
                  );
                },
                child: IgnorePointer(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: Row(
                      children: [
                        _MarqueeLabel(
                          text: joined,
                          color: widget.palette.marqueeFg,
                        ),
                        const SizedBox(width: 36),
                        _MarqueeLabel(
                          text: joined,
                          color: widget.palette.marqueeFg,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MarqueeLabel extends StatelessWidget {
  const _MarqueeLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        ),
      ),
    );
  }
}
