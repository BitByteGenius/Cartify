import 'package:cartify/common_widget/widgets/custom_shapes/container/circular_container.dart';
import 'package:cartify/common_widget/widgets/custom_shapes/curved_edges/curved_edge_widget.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class TPrimaryHeaderContainer extends StatelessWidget {
  const TPrimaryHeaderContainer({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TCurvedEdgeWidget(
      child: Container(
        color: AppColors.primary,
        padding: const EdgeInsets.only(bottom: 0),
        child: Stack(
          children: [
            Positioned(
              top: -150,
              right: -250,
              child: TCircularContainer(
                backgroundColor: AppColors.secondary.withValues(alpha: 0.10),
              ),
            ),
            Positioned(
              top: 100,
              right: -300,
              child: TCircularContainer(
                backgroundColor: AppColors.onPrimary.withValues(alpha: 0.07),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}
