import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:flutter/material.dart';

class TCategoryShimmer extends StatelessWidget {
  const TCategoryShimmer({
    super.key,
    this.itemCount = 6,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        itemCount: itemCount,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, _) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TShimmerEffect(width: 58, height: 78, radius: 13.5),
              SizedBox(height: 4),
              TShimmerEffect(width: 44, height: 9, radius: 5),
            ],
          );
        },
      ),
    );
  }
}
