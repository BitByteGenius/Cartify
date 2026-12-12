import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class CategoryPortraitCard extends StatelessWidget {
  const CategoryPortraitCard({
    super.key,
    required this.image,
    required this.title,
    this.textColor = AppColors.onPrimary,
    this.onTap,
    this.width = 58,
    this.aspectRatio = 3 / 4,
  });

  final String image;
  final String title;
  final Color textColor;
  final VoidCallback? onTap;
  final double width;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final isNetwork = image.startsWith('http');
    final cardHeight = width / aspectRatio;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Compact portrait container with crisp 0.5dp liquid-glass border
            Container(
              width: width,
              height: cardHeight,
              padding: const EdgeInsets.all(0.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.35),
                    Colors.white.withValues(alpha: 0.12),
                    Colors.white.withValues(alpha: 0.24),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.5),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.5),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.18),
                          Colors.white.withValues(alpha: 0.05),
                        ],
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Padding(
                          padding: EdgeInsets.all(isNetwork ? 2 : 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: isNetwork
                                ? CachedNetworkImage(
                                    imageUrl: image,
                                    fit: BoxFit.cover,
                                    memCacheWidth: 220,
                                    placeholder: (_, _) => TShimmerEffect(
                                      width: width - 4,
                                      height: cardHeight - 4,
                                      radius: 10,
                                    ),
                                    errorWidget: (_, _, _) => const Center(
                                      child: Icon(
                                        Iconsax.category,
                                        color: AppColors.onPrimary,
                                        size: 20,
                                      ),
                                    ),
                                  )
                                : image.isNotEmpty
                                    ? Image(
                                        image: AssetImage(image),
                                        fit: BoxFit.contain,
                                        color: AppColors.onPrimary,
                                      )
                                    : const Center(
                                        child: Icon(
                                          Iconsax.category,
                                          color: AppColors.onPrimary,
                                          size: 20,
                                        ),
                                      ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: cardHeight * 0.26,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.18),
                                    Colors.white.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: textColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
