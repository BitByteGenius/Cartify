import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/screens/order/widgets/orders_list.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cfg = AppConfigController.orRegister.config.value;
    return Scaffold(
      appBar: TAppBar(
        title: Text(
          cfg.myOrdersTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        showBackArrow: true,
      ),
      body: const Padding(
        padding: EdgeInsets.all(TSizes.defaultSpace),
        child: TOrderListItems(),
      ),
    );
  }
}
