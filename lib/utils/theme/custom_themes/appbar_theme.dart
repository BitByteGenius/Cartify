import 'package:cartify/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class TAppBarTheme {
  TAppBarTheme._();

  static AppBarThemeData get lightAppBarTheme => AppTheme.lightTheme.appBarTheme;
  static AppBarThemeData get darkAppBarTheme => AppTheme.darkTheme.appBarTheme;
}
