import 'package:cartify/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class TOutlinedButtonTheme {
  TOutlinedButtonTheme._();

  static OutlinedButtonThemeData get lightOutlinedButtonTheme =>
      AppTheme.lightTheme.outlinedButtonTheme;
  static OutlinedButtonThemeData get darkOutlinedButtonTheme =>
      AppTheme.darkTheme.outlinedButtonTheme;
}
