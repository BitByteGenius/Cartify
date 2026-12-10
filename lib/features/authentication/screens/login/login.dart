import 'package:cartify/common_widget/widgets/login_singup/form_divider.dart';
import 'package:cartify/common_widget/widgets/login_singup/social_buttons.dart';
import 'package:cartify/features/authentication/screens/login/widgets/login_form.dart';
import 'package:cartify/features/authentication/screens/login/widgets/login_header.dart';
import 'package:cartify/features/authentication/screens/widgets/auth_scaffold.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/constants/text_string.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({
    super.key,
    this.isCheckoutGate = false,
    this.onExplore,
  });

  final bool isCheckoutGate;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBackButton: isCheckoutGate,
      onExplore: onExplore,
      header: TLoginHeader(isCheckoutGate: isCheckoutGate),
      footer: Column(
        children: [
          TFormDivider(dividerText: TTexts.orSignInWith.capitalize!),
          const SizedBox(height: TSizes.spaceBtwItems),
          const TSocialButtons(),
        ],
      ),
      child: const TLoginForm(),
    );
  }
}

