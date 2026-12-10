import 'package:cartify/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class TShadowStyle {
  static const verticalProductShadow = BoxShadow(
    color: AppColors.shadow,
    blurRadius: 16,
    spreadRadius: 0,
    offset: Offset(0, 4),
  );
}
