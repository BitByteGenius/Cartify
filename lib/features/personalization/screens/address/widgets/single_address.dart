// import 'package:cartify/common_widget/widgets/rounded_container.dart';
// import 'package:cartify/utils/constants/colors.dart';
// import 'package:cartify/utils/constants/sizes.dart';
// import 'package:cartify/utils/helpers/helper_function.dart';
// import 'package:flutter/material.dart';
// import 'package:iconsax/iconsax.dart';

// class TSingleAddress extends StatelessWidget {
//   const TSingleAddress({super.key, required this.selectedAddress});

//   final bool selectedAddress;

//   @override
//   Widget build(BuildContext context) {
//     final dark = THelperFunction.isDarkMode(context);
//     return TRoundedContainer(
//       padding: const EdgeInsets.all(TSizes.md),
//       width: double.infinity,
//       showBorder: true,
//       backgroundColor: selectedAddress
//           ? TColors.primary.withValues(alpha: 0.5)
//           : Colors.transparent,
//       borderColor: selectedAddress ? Colors.transparent : dark ? TColors.darkGrey: TColors.grey,
//       margin: EdgeInsets.only(bottom: TSizes.spaceBtwItems),
//       child: Stack(
//         children: [
//           Positioned(
//             right: 5,
//             top: 0,
//             child: Icon(selectedAddress ? Iconsax.tick_circle5: null,
//             color: selectedAddress ? dark ? TColors.light: TColors.dark:null),
//           ),
//            Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Rahul Singh',
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//                 style: Theme.of(context).textTheme.titleLarge,
//               ),
//               const SizedBox(height: TSizes.sm / 2,),
//               const Text('+91-6002515672', maxLines: 1, overflow: TextOverflow.ellipsis),
//               const SizedBox(height: TSizes.sm / 2),
//               const Text('781010, Kamakhya Assam', softWrap: true),
//             ],
//            )
//         ],
//       ),
//     );
//   }
// }


import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/personalization/controllers/address_controller.dart';
import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class TSingleAddress extends StatelessWidget {
  const TSingleAddress({
    super.key,
    required this.address,
  });

  final AddressModel address;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final controller = AddressController.instance;

    return GestureDetector(
      onTap: () => controller.selectAddress(address.id),
      child: TRoundedContainer(
        padding: const EdgeInsets.all(TSizes.md),
        width: double.infinity,
        showBorder: true,
        backgroundColor: address.selectedAddress
            ? (dark
                ? AppColors.primary.withValues(alpha: 0.35)
                : AppColors.primaryLight)
            : (dark ? AppColors.darkSurface : AppColors.surface),
        borderColor: address.selectedAddress
            ? AppColors.primary
            : (dark ? AppColors.darkBorder : AppColors.border),
        margin: const EdgeInsets.only(bottom: TSizes.spaceBtwItems),
        child: Stack(
          children: [
            if (address.selectedAddress)
              Positioned(
                right: 5,
                top: 0,
                child: Icon(
                  Iconsax.tick_circle5,
                  color: dark ? AppColors.primaryLight : AppColors.primary,
                ),
              ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  address.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: TSizes.sm / 2),

                Text(address.phoneNumber),

                const SizedBox(height: TSizes.sm / 2),

                Text(
                  "${address.street}, ${address.city}, ${address.state}, ${address.country} - ${address.postalCode}",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}