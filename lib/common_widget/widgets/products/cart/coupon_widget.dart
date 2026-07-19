import 'package:cartify/common_widget/widgets/rounded_container.dart';
import 'package:cartify/utils/constants/colors.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TCouponCode extends StatelessWidget {
  const TCouponCode({
    super.key,
  });


  @override
  Widget build(BuildContext context) {
   final dark = THelperFunction.isDarkMode(context);
    return TRoundedContainer(
     showBorder: true,
     backgroundColor: dark ? TColors.dark : TColors.white,
     padding: const EdgeInsets.only(top: TSizes.sm, bottom: TSizes.sm, right: TSizes.sm, left: TSizes.md),
     child: Row(
      children: [
        Flexible(child: TextFormField(
          decoration: const InputDecoration(
            hintText: 'Have a promo code? Enter here',
            border: InputBorder.none,
            focusedBorder: InputBorder.none,
            enabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            ),
          ),
        ),
        //----Button----
    
        SizedBox(
          width:80,
          child: ElevatedButton(onPressed: (){},
           style: ElevatedButton.styleFrom(
            foregroundColor: dark ? TColors.white.withValues(alpha: 0.5) : TColors.dark.withValues(alpha: 0.5),
            backgroundColor: Colors.grey.withValues(alpha: 0.2),
            side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        child: const Text ('Apply'),
        )
       ),   
      ],
     ),
    );
  }
}