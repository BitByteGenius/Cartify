import 'package:cartify/features/shop/models/app_config_model.dart';
import 'package:cartify/features/shop/models/brand_storefront_model.dart';
import 'package:cartify/features/shop/screens/brand/widgets/brand_theme_resolver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Expandable "Brand Story & Freshness Promise" editorial footer card with
/// 3 trust promises, rating breakdown bars, and Share Brand action.
class BrandStoryFooterCard extends StatefulWidget {
  const BrandStoryFooterCard({
    super.key,
    required this.profile,
    required this.labels,
    required this.palette,
  });

  final BrandProfileModel profile;
  final BrandUiLabels labels;
  final BrandPalette palette;

  @override
  State<BrandStoryFooterCard> createState() => _BrandStoryFooterCardState();
}

class _BrandStoryFooterCardState extends State<BrandStoryFooterCard> {
  bool _expanded = false;

  void _shareBrand() {
    final link = 'https://ojikart.app/brands/${widget.profile.id}';
    Clipboard.setData(ClipboardData(text: '${widget.profile.name} — $link'));
    HapticFeedback.selectionClick();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.profile.name} ${widget.labels.copiedToastSuffix}',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final palette = widget.palette;

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: palette.softSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.hairline, width: 0.9),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = !_expanded),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.labels.storyTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: palette.heading,
                        ),
                      ),
                    ),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: palette.muted,
                    ),
                  ],
                ),
              ),
              if (p.trustBadges.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < p.trustBadges.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: palette.cardSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: palette.hairline,
                              width: 0.7,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                resolveAppIconKey(p.trustBadges[i].iconKey),
                                size: 18,
                                color: palette.accent,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.trustBadges[i].title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: palette.heading,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: !_expanded
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (p.originStory.isNotEmpty)
                              Text(
                                p.originStory,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: palette.body,
                                  height: 1.4,
                                ),
                              ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.rating.toStringAsFixed(1),
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: palette.heading,
                                      ),
                                    ),
                                    Text(
                                      '${p.formattedRatingCount} ${widget.labels.ratingsSuffix}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: palette.muted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    children: [
                                      for (var star = 5; star >= 3; star--)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 1.5,
                                          ),
                                          child: Row(
                                            children: [
                                              Text(
                                                '$star★',
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: palette.muted,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  child:
                                                      LinearProgressIndicator(
                                                    value: (p.ratingDistribution[
                                                                star] ??
                                                            0.1)
                                                        .clamp(0.0, 1.0),
                                                    minHeight: 5,
                                                    backgroundColor:
                                                        palette.hairline,
                                                    valueColor:
                                                        AlwaysStoppedAnimation(
                                                      palette.accent,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: OutlinedButton.icon(
                  key: const Key('brand_share_btn'),
                  onPressed: _shareBrand,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.accent,
                    side: BorderSide(color: palette.accent, width: 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  icon: const Icon(Icons.share_outlined, size: 17),
                  label: Text(
                    widget.labels.shareBrandLabel,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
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
