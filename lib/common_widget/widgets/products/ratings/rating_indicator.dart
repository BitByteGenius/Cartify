import 'package:cartify/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:iconsax/iconsax.dart';

class TRtingBarIndicator extends StatelessWidget {
  const TRtingBarIndicator({
    super.key,
    required this.rating,
  });

  final double rating;

  @override
  Widget build(BuildContext context) {
    return RatingBarIndicator(
      rating: rating,
      itemSize: 20,
      unratedColor: AppColors.border,
      itemBuilder: (_, _) => const Icon(
        Iconsax.star1,
        color: AppColors.secondary,
      ),
    );
  }
}
