// import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
// import 'package:cartify/features/personalization/screens/address/widgets/add_new_address.dart';
// import 'package:cartify/features/personalization/screens/address/widgets/single_address.dart';
// import 'package:cartify/utils/constants/colors.dart';
// import 'package:cartify/utils/constants/sizes.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:iconsax/iconsax.dart';

// class UserAddressScreen extends StatelessWidget {
//   const UserAddressScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: TColors. primary,
//         onPressed: () => Get.to(() => const AddNewAddressScreen()),
//         child: const Icon(Iconsax.add, color: TColors.white,),

//       ),
//       appBar: TAppBar(
//         showBackArrow: true,
//         title: Text('Addresses', style: Theme.of(context).textTheme.displaySmall,)
//       ),
//       body: const SingleChildScrollView(
//         child: Padding(padding: EdgeInsets.all(TSizes.defaultSpace),
//         child: Column(
//           children: [
//             TSingleAddress(selectedAddress: false),
//             TSingleAddress(selectedAddress: true),
//           ],
//         ),
//         ),
//       ),
//     );
//   }
// }


import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/personalization/controllers/address_controller.dart';
import 'package:cartify/features/personalization/screens/address/widgets/add_new_address.dart';
import 'package:cartify/features/personalization/screens/address/widgets/single_address.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class UserAddressScreen extends StatelessWidget {
  const UserAddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AddressController());

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Get.to(() => const AddNewAddressScreen()),
        child: const Icon(
          Iconsax.add,
          color: AppColors.onPrimary,
        ),
      ),

      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          'Addresses',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.addresses.isEmpty) {
          return const Center(
            child: Text("No addresses found"),
          );
        }

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            child: Column(
              children: controller.addresses
                  .map(
                    (address) => TSingleAddress(
                      address: address,
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      }),
    );
  }
}