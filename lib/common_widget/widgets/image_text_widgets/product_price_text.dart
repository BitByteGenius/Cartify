import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/core/theme/app_text_styles.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TProductPriceText extends StatelessWidget {
  const TProductPriceText({
    super.key,
    this.currencySign,
    required this.price,
    this.isLarge = false,
    this.maxLines = 1,
    this.lineThrough = false,
  });

  final String? currencySign;
  final String price;
  final int maxLines;
  final bool isLarge;
  final bool lineThrough;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final priceColor = dark ? AppColors.primaryLight : AppColors.primary;
    final symbol =
        currencySign ?? AppConfigController.orRegister.config.value.currencySymbol;

    return Text(
      symbol + price,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: (isLarge
              ? Theme.of(context).textTheme.headlineMedium!
              : AppTextStyles.productPrice)
          .copyWith(
        color: priceColor,
        fontWeight: FontWeight.w700,
        decoration: lineThrough ? TextDecoration.lineThrough : null,
      ),
    );
  }
}
