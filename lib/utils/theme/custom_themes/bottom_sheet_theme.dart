import 'package:cartify/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class TBottomSheetTheme {
  TBottomSheetTheme._();

  static BottomSheetThemeData get lightBottomSheetTheme =>
      AppTheme.lightTheme.bottomSheetTheme;
  static BottomSheetThemeData get darkBottomSheetTheme =>
      AppTheme.darkTheme.bottomSheetTheme;
}
