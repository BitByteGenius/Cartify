import 'package:cartify/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class TCheckboxTheme {
  TCheckboxTheme._();

  static CheckboxThemeData get lightCheckboxTheme =>
      AppTheme.lightTheme.checkboxTheme;
  static CheckboxThemeData get darkCheckboxTheme =>
      AppTheme.darkTheme.checkboxTheme;
}
