import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class TCircularImage extends StatelessWidget {
  const TCircularImage({
    super.key,
    this.width = 56,
    this.height = 56,
    this.overlayColor,
    this.backgroundColor,
    required this.image,
    this.fit = BoxFit.cover,
    this.padding = TSizes.sm,
    this.isNetworkImage = false,
  });

  final BoxFit? fit;
  final String image;
  final bool isNetworkImage;
  final Color? overlayColor;
  final Color? backgroundColor;
  final double width, height, padding;

  @override
  Widget build(BuildContext context) {
    final useNetwork = isNetworkImage || image.startsWith('http');
    final dark = THelperFunction.isDarkMode(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = (width * dpr).round().clamp(32, 512);
    final cacheH = (height * dpr).round().clamp(32, 512);

    Widget buildChild() {
      if (image.isEmpty) {
        return Icon(
          Iconsax.shop,
          size: width * 0.45,
          color: dark ? AppColors.primaryLight : AppColors.primary,
        );
      }
      if (useNetwork) {
        return CachedNetworkImage(
          imageUrl: image,
          fit: fit ?? BoxFit.cover,
          width: width,
          height: height,
          memCacheWidth: cacheW,
          memCacheHeight: cacheH,
          fadeInDuration: Duration.zero,
          placeholder: (_, _) => ColoredBox(
            color: dark
                ? AppColors.darkSurfaceVariant
                : AppColors.surfaceVariant,
          ),
          errorWidget: (context, url, error) => Icon(
            Iconsax.shop,
            size: width * 0.45,
            color: dark ? AppColors.primaryLight : AppColors.primary,
          ),
        );
      }
      return Image(
        fit: fit,
        gaplessPlayback: true,
        image: AssetImage(image),
        color: overlayColor,
        errorBuilder: (_, _, _) => Icon(
          Iconsax.shop,
          size: width * 0.45,
          color: dark ? AppColors.primaryLight : AppColors.primary,
        ),
      );
    }

    return ClipOval(
      child: Container(
        width: width,
        height: height,
        padding: EdgeInsets.all(useNetwork ? 0 : padding),
        decoration: BoxDecoration(
          color: backgroundColor ??
              (dark ? AppColors.darkSurface : AppColors.surface),
          borderRadius: BorderRadius.circular(100),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: Center(child: buildChild()),
        ),
      ),
    );
  }
}
