import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:flutter/material.dart';

/// Layout-matched shimmer skeleton for the Next-Gen Product Details Page.
class PdpShimmerSkeleton extends StatelessWidget {
  const PdpShimmerSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    return RepaintBoundary(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TShimmerEffect(width: screenW, height: screenW * 0.88, radius: 0),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      TShimmerEffect(width: 58, height: 58, radius: 12),
                      SizedBox(width: 10),
                      TShimmerEffect(width: 58, height: 58, radius: 12),
                      SizedBox(width: 10),
                      TShimmerEffect(width: 58, height: 58, radius: 12),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const TShimmerEffect(width: 150, height: 22, radius: 6),
                  const SizedBox(height: 10),
                  const TShimmerEffect(width: 280, height: 26, radius: 6),
                  const SizedBox(height: 8),
                  const TShimmerEffect(width: 210, height: 16, radius: 6),
                  const SizedBox(height: 14),
                  const TShimmerEffect(width: 130, height: 28, radius: 8),
                  const SizedBox(height: 18),
                  Row(
                    children: const [
                      TShimmerEffect(width: 130, height: 112, radius: 14),
                      SizedBox(width: 10),
                      TShimmerEffect(width: 130, height: 112, radius: 14),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
