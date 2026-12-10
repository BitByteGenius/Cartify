import 'package:cartify/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Backwards-compatible alias delegating to [AppTheme].
class TAppTheme {
  TAppTheme._();

  static ThemeData get lightTheme => AppTheme.lightTheme;
  static ThemeData get darkTheme => AppTheme.darkTheme;
}
