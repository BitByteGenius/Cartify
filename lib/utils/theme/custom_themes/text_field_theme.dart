import 'package:cartify/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class TTextFormFieldTheme {
  TTextFormFieldTheme._();

  static InputDecorationThemeData get lightTextFormFieldTheme =>
      AppTheme.lightTheme.inputDecorationTheme;
  static InputDecorationThemeData get darkInputDecorationTheme =>
      AppTheme.darkTheme.inputDecorationTheme;
}
