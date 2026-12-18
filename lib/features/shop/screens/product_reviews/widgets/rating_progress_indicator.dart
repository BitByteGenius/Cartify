import 'package:cartify/features/shop/screens/product_reviews/widgets/progress_indicator_and_rating.dart';
import 'package:flutter/material.dart';

class TOverallProductRating extends StatelessWidget {
  const TOverallProductRating({
    super.key,
    required this.averageRating,
    required this.breakdown,
  });

  final double averageRating;
  final Map<int, double> breakdown;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            averageRating.toStringAsFixed(1),
            style: Theme.of(context).textTheme.displayLarge,
          ),
        ),
        Expanded(
          flex: 7,
          child: Column(
            children: [
              for (var star = 5; star >= 1; star--)
                TRatingProgressIndicator(
                  text: '$star',
                  value: (breakdown[star] ?? 0.0).clamp(0.0, 1.0),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
