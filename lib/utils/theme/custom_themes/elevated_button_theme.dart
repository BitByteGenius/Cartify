import 'package:cartify/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class TElevatedButtonTheme {
  TElevatedButtonTheme._();

  static ElevatedButtonThemeData get lightElevatedButtonTheme =>
      AppTheme.lightTheme.elevatedButtonTheme;
  static ElevatedButtonThemeData get darkElevatedButtonTheme =>
      AppTheme.darkTheme.elevatedButtonTheme;
}
