import 'package:flutter/material.dart';

class TSectionHeading extends StatelessWidget {
  const TSectionHeading({
    super.key,
    this.textColor,
    this.showActionButton = true,
    required this.title,
    this.buttonTitle = 'View all',
    this.onPressed,
  });

  final Color? textColor;
  final bool showActionButton;
  final String title, buttonTitle;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    final textWidget = Text(
      title,
      style: Theme.of(context).textTheme.headlineSmall!.apply(color: textColor),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              textWidget,
              if (showActionButton) ...[
                const SizedBox(width: 8),
                TextButton(onPressed: onPressed, child: Text(buttonTitle)),
              ],
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: textWidget),
            if (showActionButton) ...[
              const SizedBox(width: 8),
              TextButton(onPressed: onPressed, child: Text(buttonTitle)),
            ],
          ],
        );
      },
    );
  }
}
