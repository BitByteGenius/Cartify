import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class TRoundedImage extends StatelessWidget {
  const TRoundedImage({
    super.key,
    this.border,
    this.padding,
    this.onPressed,
    this.width,
    this.height,
    this.applyImageRadius = true,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.backgroundColor,
    this.isNetworkImage = false,
    this.borderRadius = TSizes.md,
  });

  final double? width, height;
  final String imageUrl;
  final bool applyImageRadius;
  final BoxBorder? border;
  final Color? backgroundColor;
  final BoxFit? fit;
  final EdgeInsetsGeometry? padding;
  final bool isNetworkImage;
  final VoidCallback? onPressed;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final useNetwork = isNetworkImage || imageUrl.startsWith('http');

    Widget buildImage() {
      if (imageUrl.isEmpty) {
        return const Center(
          child: Icon(Iconsax.shopping_bag, color: AppColors.primary, size: 32),
        );
      }
      if (useNetwork) {
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final cacheW = width != null && width!.isFinite
            ? (width! * dpr).round().clamp(64, 1200)
            : 960;
        final cacheH = height != null && height!.isFinite
            ? (height! * dpr).round().clamp(64, 1200)
            : null;
        return CachedNetworkImage(
          imageUrl: imageUrl,
          fit: fit ?? BoxFit.cover,
          width: width,
          height: height,
          memCacheWidth: cacheW,
          memCacheHeight: cacheH,
          fadeInDuration: const Duration(milliseconds: 140),
          filterQuality: FilterQuality.medium,
          placeholder: (_, _) => ColoredBox(
            color: AppColors.surfaceVariant,
            child: SizedBox(width: width ?? 120, height: height ?? 120),
          ),
          errorWidget: (_, _, _) => Container(
            color: AppColors.primaryLight.withValues(alpha: 0.4),
            child: const Center(
              child: Icon(
                Iconsax.shopping_bag,
                color: AppColors.primary,
                size: 32,
              ),
            ),
          ),
        );
      }
      return Image(
        fit: fit ?? BoxFit.contain,
        image: AssetImage(imageUrl),
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Iconsax.image, color: AppColors.hint, size: 32),
        ),
      );
    }

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: width,
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          border: border,
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: ClipRRect(
          borderRadius: applyImageRadius
              ? BorderRadius.circular(borderRadius)
              : BorderRadius.zero,
          child: buildImage(),
        ),
      ),
    );
  }
}
