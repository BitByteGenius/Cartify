import 'dart:ui' show PointerDeviceKind;

import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Responsive, curved architectural authentication scaffold shared across
/// Login and Sign Up screens.
///
/// Features a deep Forest Green curved canopy rimmed in Champagne Gold,
/// an interactive pull-down motion capsule at the top (without Skip/arrows),
/// and a floating pill-curved form card centered over Warm Ivory.
class AuthScaffold extends StatefulWidget {
  const AuthScaffold({
    super.key,
    required this.header,
    required this.child,
    this.footer,
    this.showBackButton = false,
    this.onExplore,
  });

  final Widget header;
  final Widget child;
  final Widget? footer;
  final bool showBackButton;
  final VoidCallback? onExplore;

  @override
  State<AuthScaffold> createState() => _AuthScaffoldState();
}

class _AuthScaffoldState extends State<AuthScaffold>
    with SingleTickerProviderStateMixin {
  static const double _triggerThreshold = 64.0;
  static const double _maxPullDistance = 110.0;

  late final AnimationController _cueController;
  double _headerDragDistance = 0.0;
  double _scrollPullDistance = 0.0;
  bool _crossedThreshold = false;
  bool _hasTriggered = false;

  double get _effectivePull =>
      (_headerDragDistance > _scrollPullDistance
              ? _headerDragDistance
              : _scrollPullDistance)
          .clamp(0.0, _maxPullDistance);

  double get _pullProgress =>
      (_effectivePull / _triggerThreshold).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _cueController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    )..repeat();
  }

  @override
  void dispose() {
    _cueController.dispose();
    super.dispose();
  }

  void _triggerExplore() {
    if (_hasTriggered) return;
    _hasTriggered = true;
    HapticFeedback.mediumImpact();

    if (widget.onExplore != null) {
      widget.onExplore!();
      return;
    }
    if (Get.isRegistered<AuthenticationRepo>()) {
      AuthenticationRepo.instance.continueAsGuest();
    }
  }

  void _updateThresholdHaptic(double nextDistance) {
    final crossed = nextDistance >= _triggerThreshold;
    if (crossed && !_crossedThreshold) {
      HapticFeedback.selectionClick();
    }
    _crossedThreshold = crossed;
  }

  void _onHeaderDragUpdate(DragUpdateDetails details) {
    if (_hasTriggered) return;
    final next = (_headerDragDistance + details.delta.dy).clamp(
      0.0,
      _maxPullDistance,
    );
    _updateThresholdHaptic(next);
    setState(() {
      _headerDragDistance = next;
    });
  }

  void _onHeaderDragEnd(DragEndDetails details) {
    if (_hasTriggered) return;
    final velocity = details.primaryVelocity ?? 0.0;
    if (_headerDragDistance >= _triggerThreshold ||
        (_headerDragDistance >= 36.0 && velocity > 350.0)) {
      _triggerExplore();
      return;
    }
    setState(() {
      _headerDragDistance = 0.0;
      _crossedThreshold = false;
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_hasTriggered) return false;

    if (notification is ScrollUpdateNotification) {
      if (notification.dragDetails != null) {
        final overscroll = notification.metrics.pixels < 0
            ? (-notification.metrics.pixels).clamp(0.0, _maxPullDistance)
            : 0.0;
        if (overscroll != _scrollPullDistance) {
          _updateThresholdHaptic(overscroll);
          setState(() {
            _scrollPullDistance = overscroll;
          });
        }
      } else if (_scrollPullDistance > 0) {
        if (_scrollPullDistance >= _triggerThreshold) {
          _triggerExplore();
        } else {
          setState(() {
            _scrollPullDistance = 0.0;
            _crossedThreshold = false;
          });
        }
      }
    } else if (notification is ScrollEndNotification) {
      if (_scrollPullDistance >= _triggerThreshold) {
        _triggerExplore();
      } else if (_scrollPullDistance > 0) {
        setState(() {
          _scrollPullDistance = 0.0;
          _crossedThreshold = false;
        });
      }
    }

    return false;
  }

  ThemeData _buildCurvedCardTheme(BuildContext context, bool dark) {
    final base = Theme.of(context);
    final fill = dark ? AppColors.darkSurfaceVariant : AppColors.background;
    final borderColor = dark ? AppColors.darkBorder : AppColors.border;

    OutlineInputBorder fieldBorder(Color color, {double width = 1.0}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return base.copyWith(
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 15,
        ),
        border: fieldBorder(borderColor),
        enabledBorder: fieldBorder(borderColor),
        focusedBorder: fieldBorder(
          dark ? AppColors.primaryLight : AppColors.primary,
          width: 1.5,
        ),
        errorBorder: fieldBorder(AppColors.error),
        focusedErrorBorder: fieldBorder(AppColors.error, width: 1.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 2,
          shadowColor: AppColors.primary.withValues(alpha: 0.35),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dark ? AppColors.darkHeading : AppColors.primary,
          minimumSize: const Size(double.infinity, 50),
          side: BorderSide(
            color: dark ? AppColors.darkBorder : AppColors.border,
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final bgColor = dark ? AppColors.darkBackground : AppColors.background;
    final surfaceColor = dark ? AppColors.darkSurface : AppColors.surface;
    final borderColor = dark ? AppColors.darkBorder : AppColors.border;
    final canopyTopColor = dark ? AppColors.darkSurface : AppColors.primaryDark;
    final canopyBottomColor = AppColors.primary;
    final canPop = widget.showBackButton && Navigator.of(context).canPop();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: bgColor,
        resizeToAvoidBottomInset: true,
        body: Column(
          children: [
            // Top Forest Green bar seamlessly joined to status bar & canopy
            Container(
              color: canopyTopColor,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    TSizes.md,
                    TSizes.xs + 2,
                    TSizes.md,
                    TSizes.sm + (_effectivePull * 0.18),
                  ),
                  child: Row(
                    children: [
                      if (canPop)
                        Material(
                          color: AppColors.onPrimary.withValues(alpha: 0.14),
                          shape: CircleBorder(
                            side: BorderSide(
                              color: AppColors.onPrimary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: IconButton(
                            tooltip: 'Back',
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 17,
                              color: AppColors.onPrimary,
                            ),
                            onPressed: () => Get.back(),
                          ),
                        )
                      else
                        const SizedBox(width: 40),
                      Expanded(
                        child: Center(
                          child: GestureDetector(
                            key: const Key('auth_browse_gesture'),
                            behavior: HitTestBehavior.opaque,
                            onVerticalDragUpdate: _onHeaderDragUpdate,
                            onVerticalDragEnd: _onHeaderDragEnd,
                            child: _TopPullGestureBar(
                              cueAnimation: _cueController,
                              pullProgress: _pullProgress,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
              ),
            ),

            // Scrollable Curved Hero + Floating Card + Footer
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 360 ||
                      constraints.maxHeight < 580;
                  final horizontalPadding =
                      isCompact ? TSizes.md : TSizes.defaultSpace;
                  final cardPadding = isCompact ? 18.0 : 24.0;

                  return NotificationListener<ScrollNotification>(
                    onNotification: _onScrollNotification,
                    child: ScrollConfiguration(
                      behavior: const MaterialScrollBehavior().copyWith(
                        dragDevices: const {
                          PointerDeviceKind.touch,
                          PointerDeviceKind.mouse,
                          PointerDeviceKind.trackpad,
                        },
                      ),
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Curved Canopy + Overlapping Floating Auth Card
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  // Curved backdrop spans edge-to-edge behind header + upper curve of card
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    height: isCompact ? 186 : 216,
                                    child: _CurvedCanopyBackdrop(
                                      topColor: canopyTopColor,
                                      bottomColor: canopyBottomColor,
                                      pullProgress: _pullProgress,
                                    ),
                                  ),

                                  // Centered Header + Floating Curved Card
                                  Center(
                                    child: ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 460),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 90),
                                        transform: Matrix4.translationValues(
                                          0,
                                          _effectivePull * 0.25,
                                          0,
                                        ),
                                        child: AnimatedOpacity(
                                          duration:
                                              const Duration(milliseconds: 120),
                                          opacity: (1.0 - (_pullProgress * 0.16))
                                              .clamp(0.8, 1.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.fromLTRB(
                                                  horizontalPadding,
                                                  isCompact ? 4 : 8,
                                                  horizontalPadding,
                                                  isCompact ? 18 : 24,
                                                ),
                                                child: widget.header,
                                              ),
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: horizontalPadding,
                                                ),
                                                child: Container(
                                                  padding:
                                                      EdgeInsets.all(cardPadding),
                                                  decoration: BoxDecoration(
                                                    color: surfaceColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            28),
                                                    border: Border.all(
                                                      color: borderColor
                                                          .withValues(
                                                              alpha: 0.85),
                                                    ),
                                                    boxShadow: dark
                                                        ? null
                                                        : [
                                                            BoxShadow(
                                                              color: AppColors
                                                                  .primaryDark
                                                                  .withValues(
                                                                      alpha:
                                                                          0.09),
                                                              blurRadius: 30,
                                                              offset:
                                                                  const Offset(
                                                                      0, 14),
                                                            ),
                                                          ],
                                                  ),
                                                  child: Theme(
                                                    data: _buildCurvedCardTheme(
                                                      context,
                                                      dark,
                                                    ),
                                                    child: widget.child,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              if (widget.footer != null)
                                Center(
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 460),
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        horizontalPadding,
                                        isCompact
                                            ? TSizes.spaceBtwItems
                                            : TSizes.spaceBtwItems + 4,
                                        horizontalPadding,
                                        TSizes.defaultSpace,
                                      ),
                                      child: widget.footer!,
                                    ),
                                  ),
                                )
                              else
                                const SizedBox(height: TSizes.defaultSpace),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurvedCanopyBackdrop extends StatelessWidget {
  const _CurvedCanopyBackdrop({
    required this.topColor,
    required this.bottomColor,
    required this.pullProgress,
  });

  final Color topColor;
  final Color bottomColor;
  final double pullProgress;

  @override
  Widget build(BuildContext context) {
    const curveDepth = 34.0;
    return CustomPaint(
      foregroundPainter: _CurvedRimPainter(
        curveDepth: curveDepth,
        rimColor: AppColors.secondary.withValues(
          alpha: 0.65 + (pullProgress * 0.3),
        ),
      ),
      child: ClipPath(
        clipper: const _CurvedCanopyClipper(curveDepth: curveDepth),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -36,
                right: -28,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondary.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                bottom: 18,
                left: -40,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.onPrimary.withValues(alpha: 0.05),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurvedCanopyClipper extends CustomClipper<Path> {
  const _CurvedCanopyClipper({required this.curveDepth});

  final double curveDepth;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, (size.height - curveDepth).clamp(0.0, size.height))
      ..quadraticBezierTo(
        size.width / 2,
        size.height + curveDepth * 0.55,
        size.width,
        (size.height - curveDepth).clamp(0.0, size.height),
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(_CurvedCanopyClipper oldClipper) =>
      oldClipper.curveDepth != curveDepth;
}

class _CurvedRimPainter extends CustomPainter {
  const _CurvedRimPainter({
    required this.curveDepth,
    required this.rimColor,
  });

  final double curveDepth;
  final Color rimColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = rimColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final startY = (size.height - curveDepth).clamp(0.0, size.height);
    final path = Path()
      ..moveTo(0, startY)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + curveDepth * 0.55,
        size.width,
        startY,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CurvedRimPainter oldDelegate) =>
      oldDelegate.rimColor != rimColor || oldDelegate.curveDepth != curveDepth;
}

class _TopPullGestureBar extends StatelessWidget {
  const _TopPullGestureBar({
    required this.cueAnimation,
    required this.pullProgress,
  });

  final Animation<double> cueAnimation;
  final double pullProgress;

  @override
  Widget build(BuildContext context) {
    final isReady = pullProgress >= 1.0;
    final orbColor = AppColors.secondary;
    final pillFill = isReady
        ? AppColors.secondary.withValues(alpha: 0.24)
        : AppColors.onPrimary.withValues(alpha: 0.12);
    final pillBorder = isReady
        ? AppColors.secondary.withValues(alpha: 0.9)
        : AppColors.onPrimary.withValues(alpha: 0.24);

    final statusText = isReady
        ? 'Release to enter Home'
        : pullProgress > 0.15
            ? 'Keep pulling to browse'
            : 'Pull down to explore';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 7 + (pullProgress * 3),
      ),
      decoration: BoxDecoration(
        color: pillFill,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: pillBorder, width: isReady ? 1.4 : 1.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated vertical motion track (no arrows)
              Container(
                width: 12,
                height: 22,
                padding: const EdgeInsets.symmetric(vertical: 2.5),
                decoration: BoxDecoration(
                  color: AppColors.onPrimary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: orbColor.withValues(alpha: 0.6),
                    width: 0.9,
                  ),
                ),
                child: AnimatedBuilder(
                  animation: cueAnimation,
                  builder: (context, _) {
                    final t = Curves.easeInOut.transform(cueAnimation.value);
                    final offset = pullProgress > 0.05
                        ? -1.0 + (2.0 * pullProgress)
                        : -1.0 + (2.0 * t);
                    final orbOpacity = pullProgress > 0.05
                        ? 1.0
                        : (t < 0.8 ? 1.0 : (1.0 - t) / 0.2);

                    return Align(
                      alignment: Alignment(0, offset),
                      child: Opacity(
                        opacity: orbOpacity.clamp(0.3, 1.0),
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: orbColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 9),
              Flexible(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: Text(
                    statusText,
                    key: ValueKey(statusText),
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppColors.onPrimary,
                          fontWeight:
                              isReady ? FontWeight.w700 : FontWeight.w600,
                          letterSpacing: 0.25,
                        ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          // Smooth expanding Champagne Gold handle bar
          Container(
            width: 34 + (pullProgress * 28),
            height: 3,
            decoration: BoxDecoration(
              color: orbColor.withValues(alpha: isReady ? 1.0 : 0.72),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
