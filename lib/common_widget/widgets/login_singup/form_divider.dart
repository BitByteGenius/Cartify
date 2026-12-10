import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TFormDivider extends StatelessWidget {
  const TFormDivider({super.key, required this.dividerText});

  final String dividerText;

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final lineColor = dark ? AppColors.darkDivider : AppColors.border;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Divider(
            color: lineColor,
            thickness: 1,
            indent: 40,
            endIndent: 8,
          ),
        ),
        Text(dividerText, style: Theme.of(context).textTheme.labelMedium),
        Flexible(
          child: Divider(
            color: lineColor,
            thickness: 1,
            indent: 8,
            endIndent: 40,
          ),
        ),
      ],
    );
  }
}
