import 'package:cartify/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class TChipTheme {
  TChipTheme._();

  static ChipThemeData get lightChipTheme => AppTheme.lightTheme.chipTheme;
  static ChipThemeData get darkChipTheme => AppTheme.darkTheme.chipTheme;
}
