import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/core/theme/app_text_styles.dart';
import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:flutter/material.dart';

/// Complete Material 3 theme configuration supporting dynamic WCAG-safe
/// accent presets, Light/Dark/AMOLED surfaces, and [OjiKartThemeExtension].
class AppTheme {
  AppTheme._();

  static const double cardRadius = 14.0;
  static const double buttonRadius = 12.0;
  static const double inputRadius = 12.0;

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(inputRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static ThemeData buildLightTheme({
    ThemeAccentPreset preset = ThemeAccentPreset.emerald,
  }) {
    final ext = OjiKartThemeExtension.fromPreset(preset, isDark: false);
    final seedScheme = ColorScheme.fromSeed(
      seedColor: ext.accent,
      brightness: Brightness.light,
    );
    final colorScheme = seedScheme.copyWith(
      primary: ext.accent,
      onPrimary: ext.onAccent,
      primaryContainer: ext.successTint,
      onPrimaryContainer: ext.heading,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.heading,
      surfaceContainerHighest: AppColors.surfaceVariant,
      onSurfaceVariant: AppColors.body,
      outline: AppColors.border,
      outlineVariant: AppColors.divider,
      shadow: AppColors.shadow,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: colorScheme,
      primaryColor: ext.accent,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: AppTextStyles.lightTextTheme,
      extensions: [ext],
      iconTheme: const IconThemeData(color: AppColors.heading, size: 24),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.heading,
        iconTheme: IconThemeData(color: AppColors.heading, size: 24),
        actionsIconTheme: IconThemeData(color: AppColors.heading, size: 24),
        titleTextStyle: AppTextStyles.sectionHeading,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: ext.accent,
          foregroundColor: ext.onAccent,
          disabledBackgroundColor: AppColors.disabled,
          disabledForegroundColor: AppColors.hint,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          textStyle: AppTextStyles.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          foregroundColor: ext.accent,
          side: BorderSide(color: ext.accent, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          textStyle: AppTextStyles.button.copyWith(color: ext.accent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ext.accent,
          textStyle: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        errorMaxLines: 3,
        prefixIconColor: AppColors.hint,
        suffixIconColor: AppColors.hint,
        labelStyle: AppTextStyles.inputLabel.copyWith(color: AppColors.body),
        hintStyle: AppTextStyles.bodyText.copyWith(color: AppColors.hint),
        floatingLabelStyle: AppTextStyles.inputLabel.copyWith(
          color: ext.accent,
        ),
        errorStyle: AppTextStyles.caption.copyWith(color: AppColors.error),
        border: _inputBorder(AppColors.border),
        enabledBorder: _inputBorder(AppColors.border),
        focusedBorder: _inputBorder(ext.accent, width: 1.5),
        errorBorder: _inputBorder(AppColors.error),
        focusedErrorBorder: _inputBorder(AppColors.error, width: 1.5),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: ext.accent,
        unselectedItemColor: AppColors.navUnselected,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: ext.successTint,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: ext.accent, size: 24);
          }
          return const IconThemeData(color: AppColors.navUnselected, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ext.accent,
            );
          }
          return const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.navUnselected,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ext.accent,
        foregroundColor: ext.onAccent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTextStyles.sectionHeading,
        contentTextStyle: AppTextStyles.bodyText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: AppColors.surface,
        modalBackgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        constraints: BoxConstraints(maxWidth: double.infinity),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1F2937),
        contentTextStyle: AppTextStyles.bodyText.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: const BorderSide(color: AppColors.border, width: 1.5),
        checkColor: WidgetStateProperty.all(ext.onAccent),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ext.accent;
          return Colors.transparent;
        }),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ext.accent;
          return AppColors.hint;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ext.accent;
          return AppColors.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ext.successTint;
          return AppColors.border;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceVariant,
        disabledColor: AppColors.disabled.withValues(alpha: 0.5),
        selectedColor: ext.accent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        labelStyle: AppTextStyles.bodyText.copyWith(color: AppColors.heading),
        secondaryLabelStyle: AppTextStyles.bodyText.copyWith(
          color: ext.onAccent,
        ),
        checkmarkColor: ext.onAccent,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  static ThemeData buildDarkTheme({
    ThemeAccentPreset preset = ThemeAccentPreset.emerald,
    bool trueBlackAmoled = false,
  }) {
    final ext = OjiKartThemeExtension.fromPreset(
      preset,
      isDark: true,
      trueBlackAmoled: trueBlackAmoled,
    );
    final scaffoldBg =
        trueBlackAmoled ? Colors.black : AppColors.darkBackground;
    final surfaceBg = ext.cardBg;
    final subtleBg = ext.surfaceSubtle;
    final borderCol = ext.hairline;

    final seedScheme = ColorScheme.fromSeed(
      seedColor: ext.accent,
      brightness: Brightness.dark,
    );
    final colorScheme = seedScheme.copyWith(
      primary: ext.accent,
      onPrimary: ext.onAccent,
      primaryContainer: ext.accent,
      onPrimaryContainer: ext.onAccent,
      secondary: AppColors.secondary,
      onSecondary: scaffoldBg,
      error: AppColors.error,
      onError: Colors.white,
      surface: surfaceBg,
      onSurface: AppColors.darkHeading,
      surfaceContainerHighest: subtleBg,
      onSurfaceVariant: AppColors.darkBody,
      outline: borderCol,
      outlineVariant: AppColors.darkDivider,
      shadow: AppColors.shadow,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: colorScheme,
      primaryColor: ext.accent,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: AppTextStyles.darkTextTheme,
      extensions: [ext],
      iconTheme: const IconThemeData(color: AppColors.darkHeading, size: 24),
      dividerTheme: DividerThemeData(
        color: borderCol,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: surfaceBg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.darkHeading,
        iconTheme: const IconThemeData(color: AppColors.darkHeading, size: 24),
        actionsIconTheme: const IconThemeData(
          color: AppColors.darkHeading,
          size: 24,
        ),
        titleTextStyle: AppTextStyles.sectionHeading.copyWith(
          color: AppColors.darkHeading,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: ext.accent,
          foregroundColor: ext.onAccent,
          disabledBackgroundColor: subtleBg,
          disabledForegroundColor: AppColors.darkHint,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          textStyle: AppTextStyles.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          foregroundColor: AppColors.darkHeading,
          side: BorderSide(color: borderCol, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          textStyle: AppTextStyles.button.copyWith(color: AppColors.darkHeading),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.secondary,
          textStyle: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: subtleBg,
        errorMaxLines: 3,
        prefixIconColor: AppColors.darkHint,
        suffixIconColor: AppColors.darkHint,
        labelStyle: AppTextStyles.inputLabel.copyWith(color: AppColors.darkBody),
        hintStyle: AppTextStyles.bodyText.copyWith(color: AppColors.darkHint),
        floatingLabelStyle: AppTextStyles.inputLabel.copyWith(
          color: AppColors.darkHeading,
        ),
        errorStyle: AppTextStyles.caption.copyWith(color: AppColors.error),
        border: _inputBorder(borderCol),
        enabledBorder: _inputBorder(borderCol),
        focusedBorder: _inputBorder(ext.accent, width: 1.5),
        errorBorder: _inputBorder(AppColors.error),
        focusedErrorBorder: _inputBorder(AppColors.error, width: 1.5),
      ),
      cardTheme: CardThemeData(
        color: surfaceBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: borderCol),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceBg,
        selectedItemColor: ext.accent,
        unselectedItemColor: AppColors.darkHint,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceBg,
        surfaceTintColor: Colors.transparent,
        indicatorColor: ext.accent,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: ext.onAccent, size: 24);
          }
          return const IconThemeData(color: AppColors.darkHint, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.darkHeading,
            );
          }
          return const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.darkHint,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ext.accent,
        foregroundColor: ext.onAccent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceBg,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppTextStyles.sectionHeading.copyWith(
          color: AppColors.darkHeading,
        ),
        contentTextStyle: AppTextStyles.bodyText.copyWith(
          color: AppColors.darkBody,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: surfaceBg,
        modalBackgroundColor: surfaceBg,
        surfaceTintColor: Colors.transparent,
        constraints: const BoxConstraints(maxWidth: double.infinity),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: subtleBg,
        contentTextStyle: AppTextStyles.bodyText.copyWith(
          color: AppColors.darkHeading,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: BorderSide(color: borderCol, width: 1.5),
        checkColor: WidgetStateProperty.all(ext.onAccent),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ext.accent;
          return Colors.transparent;
        }),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ext.accent;
          return AppColors.darkHint;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return AppColors.darkHint;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return ext.accent;
          return subtleBg;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: subtleBg,
        disabledColor: subtleBg.withValues(alpha: 0.5),
        selectedColor: ext.accent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        labelStyle: AppTextStyles.bodyText.copyWith(color: AppColors.darkHeading),
        secondaryLabelStyle: AppTextStyles.bodyText.copyWith(
          color: ext.onAccent,
        ),
        checkmarkColor: ext.onAccent,
        side: BorderSide(color: borderCol),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  static final ThemeData lightTheme = buildLightTheme();
  static final ThemeData darkTheme = buildDarkTheme();
}
