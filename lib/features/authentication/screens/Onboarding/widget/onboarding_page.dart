import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class OnBoardingPage extends StatelessWidget {
  const OnBoardingPage({
    super.key,
    required this.image,
    required this.title,
    required this.subTitle,
  });

  final String image, title, subTitle;

  @override
  Widget build(BuildContext context) {
    final isNetwork = image.startsWith('http');
    final w = THelperFunction.screenWidth() * 0.8;
    final h = THelperFunction.screenHeight() * 0.4;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Padding(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isNetwork)
            CachedNetworkImage(
              imageUrl: image,
              width: w,
              height: h,
              fit: BoxFit.contain,
              memCacheWidth: (w * dpr).round(),
            )
          else
            Image(
              alignment: Alignment.center,
              width: w,
              height: h,
              image: AssetImage(image),
            ),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: TSizes.spaceBtwItems),
          Text(
            subTitle,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
