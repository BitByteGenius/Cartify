import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class TShimmerEffect extends StatelessWidget {
  const TShimmerEffect({
    super.key,
    required this.width,
    required this.height,
    this.radius = 14,
    this.color,
  });

  final double width, height, radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? (dark ? AppColors.darkSurface : AppColors.surface),
        borderRadius: BorderRadius.circular(radius),
      ),
    );

    if (reduceMotion) {
      return RepaintBoundary(child: box);
    }

    return RepaintBoundary(
      child: Shimmer.fromColors(
        baseColor: dark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
        highlightColor: dark ? AppColors.darkBorder : AppColors.surface,
        child: box,
      ),
    );
  }
}
