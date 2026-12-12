import 'package:cartify/common_widget/widgets/images/t_rounded_image.dart';
import 'package:cartify/common_widget/widgets/texts/product_title_text.dart';
import 'package:cartify/common_widget/widgets/texts/t_brand_title_text_with_verified_icon.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/models/cart_item_model.dart';
import 'package:cartify/utils/constants/image_string.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TCartItem extends StatelessWidget {
  const TCartItem({
    super.key,
    this.cartItem,
  });

  final CartItemModel? cartItem;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final imageUrl =
        (cartItem?.image != null && cartItem!.image!.isNotEmpty)
            ? cartItem!.image!
            : TImage.productImage1;
    final isNetwork = imageUrl.startsWith('http');
    final brand = (cartItem?.brandName != null && cartItem!.brandName!.isNotEmpty)
        ? cartItem!.brandName!
        : 'OjiKart';
    final title = (cartItem?.title != null && cartItem!.title!.isNotEmpty)
        ? cartItem!.title!
        : 'Marketplace Item';
    final variationEntries =
        cartItem?.selectedVariation?.entries.toList() ?? const [];

    return Row(
      children: [
        TRoundedImage(
          imageUrl: imageUrl,
          isNetworkImage: isNetwork,
          width: 60,
          height: 60,
          padding: const EdgeInsets.all(TSizes.sm),
          backgroundColor:
              dark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
        ),
        const SizedBox(width: TSizes.spaceBtwItems),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TBrandTitleWithVerifiedIcon(title: brand),
              Flexible(
                child: TProductTitleText(
                  title: title,
                  maxLines: 1,
                ),
              ),
              if (variationEntries.isNotEmpty)
                Text.rich(
                  TextSpan(
                    children: [
                      for (final entry in variationEntries) ...[
                        TextSpan(
                          text: '${entry.key} ',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        TextSpan(
                          text: '${entry.value}  ',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
