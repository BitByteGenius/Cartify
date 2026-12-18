import 'dart:async';
import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';

class TRotatingSearchBar extends StatefulWidget {
  const TRotatingSearchBar({
    super.key,
    required this.onTap,
    this.onVoiceTap,
    this.prefixText,
    this.categories = const [],
    this.rotationInterval = const Duration(seconds: 2),
    this.height = 50,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final VoidCallback onTap;
  final VoidCallback? onVoiceTap;
  final String? prefixText;
  final List<String> categories;
  final Duration rotationInterval;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  State<TRotatingSearchBar> createState() => _TRotatingSearchBarState();
}

class _TRotatingSearchBarState extends State<TRotatingSearchBar> {
  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _restartTimer();
  }

  @override
  void didUpdateWidget(covariant TRotatingSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categories.length != widget.categories.length ||
        oldWidget.rotationInterval != widget.rotationInterval) {
      _currentIndex = 0;
      _restartTimer();
    }
  }

  List<String> get _effectiveCategories {
    if (widget.categories.isNotEmpty) return widget.categories;
    return AppConfigController.orRegister.config.value.rotatingSearchHints;
  }

  void _restartTimer() {
    _timer?.cancel();
    final items = _effectiveCategories;
    if (items.length > 1) {
      _timer = Timer.periodic(widget.rotationInterval, (_) {
        final active = _effectiveCategories;
        if (!mounted || active.isEmpty) return;
        setState(() {
          _currentIndex = (_currentIndex + 1) % active.length;
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final bgColor = dark ? AppColors.darkSurfaceVariant : AppColors.surface;
    final borderColor = dark ? AppColors.darkBorder : AppColors.border;
    final dividerColor = dark ? AppColors.darkBorder : const Color(0xFFE5E7EB);
    final hintColor = dark ? AppColors.darkHint : AppColors.hint;
    final cfg = AppConfigController.orRegister.config.value;
    final effectivePrefix = widget.prefixText ?? cfg.searchPrefix;
    final categories = _effectiveCategories;
    final currentCategory = categories.isNotEmpty
        ? categories[_currentIndex % categories.length]
        : '';

    return Padding(
      padding: widget.padding,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: const Key('home_search_bar'),
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: widget.height,
            padding: const EdgeInsets.only(left: 14, right: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: 0.8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x100F172A),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: dark ? AppColors.darkBody : const Color(0xFF6B7280),
                ),
                const SizedBox(width: 10),
                Text(
                  effectivePrefix,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: hintColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                Expanded(
                  child: RepaintBoundary(
                    child: ClipRect(
                      child: SizedBox(
                        height: 22,
                        child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 380),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        layoutBuilder: (currentChild, previousChildren) =>
                            Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            ...previousChildren,
                            ?currentChild,
                          ],
                        ),
                        transitionBuilder: (child, animation) {
                          final isIncoming =
                              child.key == ValueKey<String>(currentCategory);
                          final offsetTween = isIncoming
                              ? Tween<Offset>(
                                  begin: const Offset(0, 1.0),
                                  end: Offset.zero,
                                )
                              : Tween<Offset>(
                                  begin: const Offset(0, -1.0),
                                  end: Offset.zero,
                                );
                          return SlideTransition(
                            position: offsetTween.animate(animation),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          currentCategory,
                          key: ValueKey<String>(currentCategory),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: dark
                                        ? AppColors.darkHeading
                                        : AppColors.heading,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ),
                  ),
                ),
                ),
                Container(
                  key: const Key('home_search_mic_divider'),
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  color: dividerColor,
                ),
                InkWell(
                  key: const Key('home_search_mic_btn'),
                  borderRadius: BorderRadius.circular(18),
                  onTap: widget.onVoiceTap ?? widget.onTap,
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: Icon(
                        Icons.mic_none_rounded,
                        size: 20,
                        color: dark
                            ? AppColors.darkBody
                            : const Color(0xFF4B5563),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
