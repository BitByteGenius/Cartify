import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/features/personalization/controllers/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// User-Customizable Theme Engine screen featuring:
/// - Live Mini App Preview Card reflecting mode & accent changes instantly
/// - System / Light / Dark selector
/// - WCAG >= 4.5:1 curated accent swatches
/// - AMOLED Pure Black toggle (visible in Dark mode)
/// - Text comfort scale (`0.95 | 1.0 | 1.1`) & Reset
class ThemeStudioScreen extends StatelessWidget {
  const ThemeStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.orRegister;
    final ext = OjiKartThemeExtension.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme & Appearance'),
        actions: [
          TextButton(
            key: const Key('theme_reset_btn'),
            onPressed: () {
              HapticFeedback.selectionClick();
              controller.resetToDefault();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              sliver: SliverList.list(
                children: [
                  // 1. Live Mini App Preview Card
                  _MiniAppPreviewCard(controller: controller),
                  const SizedBox(height: 18),

                  // 2. Brightness Mode Selector
                  Text(
                    'Display Mode',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: ext.heading,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(() {
                    final activeMode = controller.themeMode.value;
                    return Row(
                      children: [
                        Expanded(
                          child: _ModeOptionCard(
                            key: const Key('theme_mode_system'),
                            icon: Icons.brightness_auto_rounded,
                            label: 'System',
                            selected: activeMode == ThemeMode.system,
                            ext: ext,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              controller.setThemeMode(ThemeMode.system);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ModeOptionCard(
                            key: const Key('theme_mode_light'),
                            icon: Icons.light_mode_rounded,
                            label: 'Light',
                            selected: activeMode == ThemeMode.light,
                            ext: ext,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              controller.setThemeMode(ThemeMode.light);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ModeOptionCard(
                            key: const Key('theme_mode_dark'),
                            icon: Icons.dark_mode_rounded,
                            label: 'Dark',
                            selected: activeMode == ThemeMode.dark,
                            ext: ext,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              controller.setThemeMode(ThemeMode.dark);
                            },
                          ),
                        ),
                      ],
                    );
                  }),

                  // AMOLED Pure Black (only when Dark theme is active)
                  Obx(() {
                    final showAmoled = isDark ||
                        controller.themeMode.value == ThemeMode.dark;
                    final enabled = controller.useTrueBlackAmoled.value;
                    if (!showAmoled) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: ext.cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: ext.hairline, width: 0.9),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'AMOLED Pure Black',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: ext.heading,
                                    ),
                                  ),
                                  Text(
                                    'Deep true-black canvas for OLED battery savings',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: ext.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              key: const Key('theme_amoled_switch'),
                              value: enabled,
                              onChanged: (v) =>
                                  controller.setTrueBlackAmoled(v),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  // 3. Accent Color Swatches Grid
                  Text(
                    'Brand Accent Color',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: ext.heading,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Every preset maintains WCAG AA (≥ 4.5:1) contrast on CTAs & badges.',
                    style: TextStyle(fontSize: 12, color: ext.muted),
                  ),
                  const SizedBox(height: 12),
                  Obx(() {
                    final selectedKey = controller.selectedAccentKey.value;
                    final presets = controller.presets;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: presets.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisExtent: 88,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                      ),
                      itemBuilder: (_, idx) {
                        final p = presets[idx];
                        final selected = p.key == selectedKey;
                        final swatchColor =
                            isDark ? p.primaryDarkMode : p.primary;
                        return GestureDetector(
                          key: Key('theme_accent_${p.key}'),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            controller.setAccentKey(p.key);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? ext.successTint : ext.cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected ? swatchColor : ext.hairline,
                                width: selected ? 1.6 : 0.9,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: swatchColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: selected
                                      ? Icon(
                                          Icons.check_rounded,
                                          size: 16,
                                          color: ensureAccessibleForeground(
                                            Colors.white,
                                            swatchColor,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  p.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: ext.heading,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }),

                  const SizedBox(height: 20),

                  // 4. Text Comfort Scale
                  Text(
                    'Text Comfort',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: ext.heading,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(() {
                    final scale = controller.fontScalePreference.value;
                    final options = const [
                      (label: 'Compact', value: 0.95),
                      (label: 'Default', value: 1.0),
                      (label: 'Large', value: 1.1),
                    ];
                    return Row(
                      children: [
                        for (var i = 0; i < options.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              key: Key('theme_text_${options[i].label.toLowerCase()}'),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                controller.setFontScale(options[i].value);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                height: 42,
                                decoration: BoxDecoration(
                                  color: (scale - options[i].value).abs() < 0.02
                                      ? ext.accent
                                      : ext.cardBg,
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(
                                    color:
                                        (scale - options[i].value).abs() < 0.02
                                            ? ext.accent
                                            : ext.hairline,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  options[i].label,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        (scale - options[i].value).abs() < 0.02
                                            ? ext.onAccent
                                            : ext.heading,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniAppPreviewCard extends StatelessWidget {
  const _MiniAppPreviewCard({required this.controller});

  final ThemeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final mode = controller.themeMode.value;
      final preset = controller.activePreset;
      final amoled = controller.useTrueBlackAmoled.value;
      final platformDark =
          MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      final isDark =
          mode == ThemeMode.dark || (mode == ThemeMode.system && platformDark);
      final previewExt = OjiKartThemeExtension.fromPreset(
        preset,
        isDark: isDark,
        trueBlackAmoled: amoled,
      );
      final bg = isDark
          ? (amoled ? Colors.black : const Color(0xFF111915))
          : const Color(0xFFF7F6F0);

      return RepaintBoundary(
        child: Container(
          key: const Key('theme_live_preview'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: previewExt.hairline, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: previewExt.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'LIVE PREVIEW',
                      style: TextStyle(
                        color: previewExt.onAccent,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: previewExt.cardBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: previewExt.hairline),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Center(
                          child: Icon(
                            Icons.shopping_bag_outlined,
                            size: 16,
                            color: previewExt.cartBagFg,
                          ),
                        ),
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              color: previewExt.accent,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '2',
                              style: TextStyle(
                                color: previewExt.onAccent,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: previewExt.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: previewExt.hairline),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: previewExt.successTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.eco_rounded,
                        color: previewExt.accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Organic Baby Spinach',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: previewExt.heading,
                            ),
                          ),
                          Text(
                            '250 g • ₹59',
                            style: TextStyle(
                              fontSize: 12,
                              color: previewExt.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: previewExt.accent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        'ADD',
                        style: TextStyle(
                          color: previewExt.onAccent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _ModeOptionCard extends StatelessWidget {
  const _ModeOptionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.ext,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final OjiKartThemeExtension ext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? ext.successTint : ext.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? ext.accent : ext.hairline,
            width: selected ? 1.5 : 0.9,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: selected ? ext.accent : ext.heading),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? ext.accent : ext.heading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
