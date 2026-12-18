import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/personalization/controllers/account_hub_controller.dart';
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
    this.memCacheWidth,
    this.memCacheHeight,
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
  final int? memCacheWidth;
  final int? memCacheHeight;

  @override
  Widget build(BuildContext context) {
    final useNetwork = isNetworkImage || imageUrl.startsWith('http');

    Widget buildImage() {
      if (imageUrl.isEmpty) {
        return const Center(
          child: Icon(Iconsax.shop, color: AppColors.primary, size: 30),
        );
      }
      if (useNetwork) {
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final quality = AccountHubController.currentImageQuality;
        final rawW = memCacheWidth ??
            (width != null && width!.isFinite
                ? (width! * dpr).round().clamp(64, 1200)
                : 480);
        final rawH = memCacheHeight ??
            (height != null && height!.isFinite
                ? (height! * dpr).round().clamp(64, 1200)
                : null);
        final cacheW = quality.scaleCachePx(rawW);
        final cacheH = rawH != null ? quality.scaleCachePx(rawH) : null;
        return CachedNetworkImage(
          imageUrl: imageUrl,
          fit: fit ?? BoxFit.cover,
          width: width,
          height: height,
          memCacheWidth: cacheW,
          memCacheHeight: cacheH,
          fadeInDuration: Duration.zero,
          filterQuality: FilterQuality.medium,
          placeholder: (_, _) => ColoredBox(
            color: backgroundColor ?? AppColors.surfaceVariant,
          ),
          errorWidget: (_, _, _) => Container(
            color: backgroundColor ?? AppColors.primaryLight.withValues(alpha: 0.35),
            child: const Center(
              child: Icon(
                Iconsax.shop,
                color: AppColors.primary,
                size: 28,
              ),
            ),
          ),
        );
      }
      return Image(
        fit: fit ?? BoxFit.contain,
        gaplessPlayback: true,
        image: AssetImage(imageUrl),
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Iconsax.shop, color: AppColors.hint, size: 28),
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
