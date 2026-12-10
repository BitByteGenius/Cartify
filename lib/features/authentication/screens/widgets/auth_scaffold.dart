import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:cartify/utils/helpers/helper_function.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Responsive authentication layout shared across Login and Sign Up screens.
///
/// Handles safe areas, keyboard insets, small-screen scrolling, max-width
/// centering on wider devices, and exposes a persistent top-right Skip action
/// so users can browse the marketplace as a guest.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.header,
    required this.child,
    this.footer,
    this.showBackButton = false,
    this.onSkip,
    this.badgeText = 'CARTIFY MARKET',
  });

  final Widget header;
  final Widget child;
  final Widget? footer;
  final bool showBackButton;
  final VoidCallback? onSkip;
  final String badgeText;

  void _handleSkip() {
    if (onSkip != null) {
      onSkip!();
      return;
    }
    if (Get.isRegistered<AuthenticationRepo>()) {
      AuthenticationRepo.instance.continueAsGuest();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunction.isDarkMode(context);
    final bgColor = dark ? AppColors.darkBackground : AppColors.background;
    final surfaceColor = dark ? AppColors.darkSurface : AppColors.surface;
    final borderColor = dark ? AppColors.darkBorder : AppColors.border;
    final canPop = showBackButton || Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: bgColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            // Persistent Top Bar: optional Back + top-right Skip
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: TSizes.md,
                vertical: TSizes.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (canPop)
                    Material(
                      color: surfaceColor,
                      shape: CircleBorder(
                        side: BorderSide(color: borderColor),
                      ),
                      child: IconButton(
                        tooltip: 'Back',
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: dark ? AppColors.darkHeading : AppColors.heading,
                        ),
                        onPressed: () => Get.back(),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: dark
                            ? AppColors.darkSurfaceVariant
                            : AppColors.primaryLight.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.secondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            badgeText,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: dark
                                      ? AppColors.darkHeading
                                      : AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                          ),
                        ],
                      ),
                    ),

                  // Top-Right Skip CTA
                  TextButton(
                    key: const Key('auth_skip_button'),
                    onPressed: _handleSkip,
                    style: TextButton.styleFrom(
                      backgroundColor: surfaceColor,
                      foregroundColor:
                          dark ? AppColors.primaryLight : AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: borderColor),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Skip',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                color: dark
                                    ? AppColors.primaryLight
                                    : AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable, responsive authentication body
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 360 ||
                      constraints.maxHeight < 620;
                  final horizontalPadding =
                      isCompact ? TSizes.md : TSizes.defaultSpace;
                  final cardPadding = isCompact ? 16.0 : 22.0;

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      isCompact ? TSizes.xs : TSizes.sm,
                      horizontalPadding,
                      TSizes.defaultSpace,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            header,
                            SizedBox(
                              height: isCompact
                                  ? TSizes.spaceBtwItems
                                  : TSizes.spaceBtwSections - 8,
                            ),
                            Container(
                              padding: EdgeInsets.all(cardPadding),
                              decoration: BoxDecoration(
                                color: surfaceColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor),
                                boxShadow: dark
                                    ? null
                                    : [
                                        BoxShadow(
                                          color: AppColors.shadow
                                              .withValues(alpha: 0.05),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                              ),
                              child: child,
                            ),
                            if (footer != null) ...[
                              SizedBox(
                                height: isCompact
                                    ? TSizes.spaceBtwItems
                                    : TSizes.spaceBtwSections - 10,
                              ),
                              footer!,
                            ],
                          ],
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
