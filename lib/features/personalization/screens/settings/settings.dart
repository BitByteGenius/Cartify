import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/authentication/screens/login/oji_kart_login_screen.dart';
import 'package:cartify/features/personalization/controllers/account_hub_controller.dart';
import 'package:cartify/features/personalization/controllers/theme_controller.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/personalization/controllers/vendor_onboarding_controller.dart';
import 'package:cartify/features/personalization/models/account_hub_models.dart';
import 'package:cartify/features/personalization/models/vendor_onboarding_models.dart';
import 'package:cartify/features/personalization/screens/address/widgets/address.dart';
import 'package:cartify/features/personalization/screens/profile/widgets/profile.dart';
import 'package:cartify/features/personalization/screens/settings/widgets/account_hub_sheets.dart';
import 'package:cartify/features/personalization/screens/theme/theme_studio_screen.dart';
import 'package:cartify/features/personalization/screens/vendor/vendor_onboarding_hub_screen.dart';
import 'package:cartify/features/personalization/screens/vendor/vendor_status_and_hub_screens.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/screens/order/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Production-grade OjiKart Account Hub (`Account` tab):
/// - Server-driven sections & feature flags (`AccountHubController`)
/// - Quick Theme Mode toggle + Theme Studio customization (`ThemeController`)
/// - State-aware "Sell on OjiKart" Vendor Partner card (`VendorOnboardingController`)
/// - Guest vs Logged-in states, Quick Actions (`Orders`, `Wallet`, `Need Help`),
///   Play-compliant OTP Delete Account, and zero starter-template leftovers
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userCtrl = UserController.orRegister;
    final cfgCtrl = AppConfigController.orRegister;
    final themeCtrl = ThemeController.orRegister;
    final hubCtrl = AccountHubController.orRegister;
    final vendorCtrl = VendorOnboardingController.orRegister;
    final ext = OjiKartThemeExtension.of(context);
    final scheme = Theme.of(context).colorScheme;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            hubCtrl.loadAccountHub(forceRefresh: true),
            vendorCtrl.loadOnboardingData(forceRefresh: true),
          ]);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Pinned Header
            SliverAppBar(
              pinned: true,
              elevation: 0,
              scrolledUnderElevation: 0.5,
              backgroundColor: scheme.surface,
              title: Obx(() {
                return Text(
                  hubCtrl.uiLabels.value.headerTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                );
              }),
              actions: [
                Obx(() {
                  final mode = themeCtrl.themeMode.value;
                  final icon = switch (mode) {
                    ThemeMode.dark => Icons.dark_mode_outlined,
                    ThemeMode.light => Icons.light_mode_outlined,
                    ThemeMode.system => Icons.brightness_auto_outlined,
                  };
                  return IconButton(
                    key: const Key('quick_theme_toggle_btn'),
                    tooltip: 'Switch theme (${themeCtrl.modeLabel})',
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    icon: Icon(icon, size: 22),
                    onPressed: () {
                      themeCtrl.cycleThemeMode();
                      TLoaders.customToast(
                        message: 'Theme: ${themeCtrl.modeLabel}',
                      );
                    },
                  );
                }),
                IconButton(
                  key: const Key('account_notifications_btn'),
                  tooltip: 'Notifications',
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: const Icon(Icons.notifications_none_rounded, size: 22),
                  onPressed: () =>
                      showNotificationsInboxSheet(context, hubCtrl),
                ),
                const SizedBox(width: 6),
              ],
            ),

            // Identity Card (Guest or Logged-in)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Obx(() {
                  final auth = Get.isRegistered<AuthenticationRepo>()
                      ? AuthenticationRepo.instance
                      : null;
                  final isLoggedIn = auth?.isLoggedIn ?? true;
                  final profile = hubCtrl.profile.value;
                  final user = userCtrl.user.value;

                  if (!isLoggedIn) {
                    return _GuestIdentityCard(
                      labels: hubCtrl.uiLabels.value,
                      ext: ext,
                      scheme: scheme,
                    );
                  }

                  final displayName = user.fullName.trim().isNotEmpty
                      ? user.fullName.trim()
                      : (profile?.name.trim() ?? '');
                  final rawPhone = user.phoneNumber.isNotEmpty
                      ? user.phoneNumber
                      : (profile?.phone ?? '');
                  final displayPhone =
                      AccountProfileModel.formatIndianPhone(rawPhone);
                  final avatarUrl = user.profilePicture.isNotEmpty
                      ? user.profilePicture
                      : (profile?.avatarUrl ?? '');

                  return _UserIdentityCard(
                    name: displayName,
                    phone: displayPhone,
                    avatarUrl: avatarUrl,
                    initials: displayName.isNotEmpty
                        ? (profile?.initials ?? '')
                        : '',
                    memberBadge: profile?.memberBadge ?? '',
                    ext: ext,
                    scheme: scheme,
                    onTapCard: () => Get.to(() => const ProfileScreen()),
                    onTapEdit: () => showEditProfileSheet(context, hubCtrl),
                  );
                }),
              ),
            ),

            // 3 Quick-Access Tiles (Orders | Wallet | Need Help)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              sliver: SliverToBoxAdapter(
                child: Obx(() {
                  final profile = hubCtrl.profile.value;
                  final labels = hubCtrl.uiLabels.value;
                  return _QuickActionRow(
                    ordersLabel: labels.ordersLabel,
                    walletLabel: labels.walletLabel,
                    helpLabel: labels.helpLabel,
                    activeOrdersCount: profile?.activeOrdersCount ?? 0,
                    walletText: profile?.formattedWallet ?? '₹0',
                    ext: ext,
                    scheme: scheme,
                    onTapOrders: () => Get.to(() => const OrderScreen()),
                    onTapWallet: () =>
                        showPaymentsAndRefundsSheet(context, hubCtrl),
                    onTapHelp: () => showHelpAndSupportSheet(context, hubCtrl),
                  );
                }),
              ),
            ),

            // Highlighted "Sell on OjiKart" Partner Card
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverToBoxAdapter(
                child: Obx(() {
                  final cfg = cfgCtrl.config.value;
                  final app = vendorCtrl.application.value;
                  if (!cfg.enableVendorOnboarding) {
                    return const SizedBox.shrink();
                  }
                  return _VendorPartnerCard(
                    application: app,
                    ext: ext,
                    scheme: scheme,
                    onOpenHubOrOnboarding: () {
                      if (app.isApprovedSeller) {
                        Get.to(() => VendorHubScreen(controller: vendorCtrl));
                      } else {
                        Get.to(() => const VendorOnboardingHubScreen());
                      }
                    },
                    onOpenOnboarding: () =>
                        Get.to(() => const VendorOnboardingHubScreen()),
                  );
                }),
              ),
            ),

            // Server-driven Card-Grouped Sections (Loading / Error / Success)
            Obx(() {
              final loading = hubCtrl.isLoading.value;
              final hasErr = hubCtrl.hasError.value;
              final sections = hubCtrl.menuSections;

              if (loading && sections.isEmpty) {
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: _AccountMenuSkeleton(ext: ext),
                  ),
                );
              }

              if (hasErr && sections.isEmpty) {
                return SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Text(hubCtrl.errorMessage.value),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () =>
                              hubCtrl.loadAccountHub(forceRefresh: true),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: sections.length,
                  itemBuilder: (ctx, index) {
                    final section = sections[index];
                    return _MenuSectionCard(
                      section: section,
                      ext: ext,
                      scheme: scheme,
                      hubCtrl: hubCtrl,
                      themeCtrl: themeCtrl,
                      onMenuTap: (item) =>
                          _handleMenuTap(ctx, item, hubCtrl, cfgCtrl),
                    );
                  },
                ),
              );
            }),

            // Logout + App Version Footer
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                kBottomNavigationBarHeight + 40 + bottomSafe,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    Obx(() {
                      final auth = Get.isRegistered<AuthenticationRepo>()
                          ? AuthenticationRepo.instance
                          : null;
                      final isLoggedIn = auth?.isLoggedIn ?? true;
                      if (!isLoggedIn) return const SizedBox.shrink();
                      final labels = hubCtrl.uiLabels.value;
                      return SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const Key('account_logout_btn'),
                          onPressed: () => _confirmLogout(context, hubCtrl),
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: Text(
                            labels.logoutLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: scheme.error,
                            side: BorderSide(
                              color: scheme.error.withValues(alpha: 0.45),
                            ),
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    Obx(() {
                      final cfg = cfgCtrl.config.value;
                      return Text(
                        '${cfg.appName} v${cfg.appVersionLabel}',
                        style: TextStyle(
                          fontSize: 12,
                          color: ext.mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleMenuTap(
    BuildContext context,
    AccountMenuItemModel item,
    AccountHubController hubCtrl,
    AppConfigController cfgCtrl,
  ) {
    switch (item.route) {
      case 'addresses':
        Get.to(() => const UserAddressScreen());
        break;
      case 'payments':
        showPaymentsAndRefundsSheet(context, hubCtrl);
        break;
      case 'coupons':
      case 'refer':
        showCouponsRewardsSheet(context, hubCtrl);
        break;
      case 'notifications':
        showNotificationPreferencesSheet(context, hubCtrl);
        break;
      case 'theme_studio':
        Get.to(() => const ThemeStudioScreen());
        break;
      case 'toggle_location':
        final prefs = hubCtrl.preferences.value;
        hubCtrl.updatePreferences(
          prefs.copyWith(geolocationEnabled: !prefs.geolocationEnabled),
        );
        break;
      case 'image_quality':
        showImageQualitySheet(context, hubCtrl);
        break;
      case 'help':
        showHelpAndSupportSheet(context, hubCtrl);
        break;
      case 'privacy':
        showAccountPrivacyAndDeleteSheet(context, hubCtrl);
        break;
      case 'share':
        final cfg = cfgCtrl.config.value;
        Clipboard.setData(
          ClipboardData(
            text: 'Shop fresh groceries on ${cfg.appName}: https://ojikart.app',
          ),
        );
        TLoaders.customToast(message: 'Invite link copied to clipboard');
        break;
      case 'about':
        showAboutOjiKartDialog(context);
        break;
      default:
        TLoaders.customToast(message: item.title);
    }
  }

  Future<void> _confirmLogout(
    BuildContext context,
    AccountHubController hubCtrl,
  ) async {
    final labels = hubCtrl.uiLabels.value;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(labels.logoutConfirmTitle),
        content: Text(labels.logoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(labels.cancelLabel),
          ),
          TextButton(
            key: const Key('confirm_logout_dialog_btn'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              labels.logoutLabel,
              style: TextStyle(color: Theme.of(ctx).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await hubCtrl.logout();
    }
  }
}

class _UserIdentityCard extends StatelessWidget {
  const _UserIdentityCard({
    required this.name,
    required this.phone,
    required this.avatarUrl,
    required this.initials,
    required this.memberBadge,
    required this.ext,
    required this.scheme,
    required this.onTapCard,
    required this.onTapEdit,
  });

  final String name;
  final String phone;
  final String avatarUrl;
  final String initials;
  final String memberBadge;
  final OjiKartThemeExtension ext;
  final ColorScheme scheme;
  final VoidCallback onTapCard;
  final VoidCallback onTapEdit;

  @override
  Widget build(BuildContext context) {
    final px = AccountHubController.currentImageQuality.scaleCachePx(140);
    return Material(
      color: ext.elevatedCardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTapCard,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: ext.hairlineBorder),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: ext.accentSoftBg,
                child: avatarUrl.isNotEmpty
                    ? ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: avatarUrl,
                          width: 60,
                          height: 60,
                          memCacheWidth: px,
                          memCacheHeight: px,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => initials.isNotEmpty
                              ? Text(
                                  initials,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                    color: ext.accessiblePrimary,
                                  ),
                                )
                              : Icon(
                                  Icons.person_outline_rounded,
                                  color: ext.accessiblePrimary,
                                  size: 26,
                                ),
                        ),
                      )
                    : initials.isNotEmpty
                        ? Text(
                            initials,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              color: ext.accessiblePrimary,
                            ),
                          )
                        : Icon(
                            Icons.person_outline_rounded,
                            color: ext.accessiblePrimary,
                            size: 26,
                          ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isNotEmpty
                          ? name
                          : (phone.isNotEmpty ? phone : 'Complete your profile'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    if ((name.isNotEmpty && phone.isNotEmpty) ||
                        name.isEmpty ||
                        memberBadge.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (name.isNotEmpty && phone.isNotEmpty)
                            Text(
                              phone,
                              style: TextStyle(
                                fontSize: 13,
                                color: ext.mutedText,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            )
                          else if (name.isEmpty)
                            Text(
                              'Tap edit to add your name & email',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: ext.mutedText,
                              ),
                            ),
                          if (memberBadge.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: ext.accentSoftBg,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: scheme.primary.withValues(alpha: 0.25),
                                  width: 0.7,
                                ),
                              ),
                              child: Text(
                                memberBadge,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: ext.accessiblePrimary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: 'Edit profile',
                child: InkWell(
                  key: const Key('account_edit_profile_btn'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: onTapEdit,
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ext.accentSoftBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: ext.hairlineBorder),
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      color: ext.accessiblePrimary,
                      size: 18,
                    ),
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

class _GuestIdentityCard extends StatelessWidget {
  const _GuestIdentityCard({
    required this.labels,
    required this.ext,
    required this.scheme,
  });

  final AccountUiLabels labels;
  final OjiKartThemeExtension ext;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ext.elevatedCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ext.hairlineBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            labels.guestTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            labels.guestSubtitle,
            style: TextStyle(fontSize: 12.5, color: ext.mutedText),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const Key('account_guest_login_btn'),
              onPressed: () => Get.to(() => const OjiKartLoginScreen()),
              style: ElevatedButton.styleFrom(
                backgroundColor: ext.ctaBg,
                foregroundColor: ext.ctaFg,
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                labels.loginCta,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionRow extends StatelessWidget {
  const _QuickActionRow({
    required this.ordersLabel,
    required this.walletLabel,
    required this.helpLabel,
    required this.activeOrdersCount,
    required this.walletText,
    required this.ext,
    required this.scheme,
    required this.onTapOrders,
    required this.onTapWallet,
    required this.onTapHelp,
  });

  final String ordersLabel;
  final String walletLabel;
  final String helpLabel;
  final int activeOrdersCount;
  final String walletText;
  final OjiKartThemeExtension ext;
  final ColorScheme scheme;
  final VoidCallback onTapOrders;
  final VoidCallback onTapWallet;
  final VoidCallback onTapHelp;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _QuickActionTile(
              key: const Key('quick_action_orders'),
              icon: Icons.shopping_bag_outlined,
              title: ordersLabel,
              badgeText: activeOrdersCount > 0
                  ? '$activeOrdersCount active'
                  : 'Track orders',
              ext: ext,
              onTap: onTapOrders,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _QuickActionTile(
              key: const Key('quick_action_wallet'),
              icon: Icons.account_balance_wallet_outlined,
              title: walletLabel,
              badgeText: walletText,
              ext: ext,
              onTap: onTapWallet,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _QuickActionTile(
              key: const Key('quick_action_help'),
              icon: Icons.support_agent_rounded,
              title: helpLabel,
              badgeText: 'Support & FAQs',
              ext: ext,
              onTap: onTapHelp,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.badgeText,
    required this.ext,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String badgeText;
  final OjiKartThemeExtension ext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ext.elevatedCardBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ext.hairlineBorder),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: ext.accessiblePrimary),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: ext.heading,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                badgeText.isNotEmpty ? badgeText : 'View',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: ext.accessiblePrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VendorPartnerCard extends StatelessWidget {
  const _VendorPartnerCard({
    required this.application,
    required this.ext,
    required this.scheme,
    required this.onOpenHubOrOnboarding,
    required this.onOpenOnboarding,
  });

  final VendorApplicationModel application;
  final OjiKartThemeExtension ext;
  final ColorScheme scheme;
  final VoidCallback onOpenHubOrOnboarding;
  final VoidCallback onOpenOnboarding;

  @override
  Widget build(BuildContext context) {
    final status = application.status;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final String title;
    final String statusChipLabel;
    final String subtitle;
    final String cta;
    final Color statusAccent;
    final Color cardBg;
    final bool useOutlinedCta;

    switch (status) {
      case VendorApplicationStatus.submitted:
      case VendorApplicationStatus.underReview:
        title = 'Application Under Review';
        statusChipLabel = 'Under Review';
        subtitle = 'Ref ${application.referenceCode} • View status & timeline';
        cta = 'Track Status →';
        statusAccent =
            isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8);
        cardBg = statusAccent.withValues(alpha: isDark ? 0.14 : 0.08);
        useOutlinedCta = false;
        break;
      case VendorApplicationStatus.actionRequired:
        title = 'Action Required';
        statusChipLabel = 'Needs Update';
        subtitle = 'Super Admin requested an update on your application';
        cta = 'Respond Now →';
        statusAccent =
            isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
        cardBg = statusAccent.withValues(alpha: isDark ? 0.14 : 0.10);
        useOutlinedCta = false;
        break;
      case VendorApplicationStatus.approved:
        title = application.isApprovedSeller
            ? 'Vendor Hub'
            : 'Partner Application Approved';
        statusChipLabel = 'Approved';
        subtitle = application.isApprovedSeller
            ? 'Approved • Manage listings, inventory & store orders'
            : 'Awaiting Super Admin product-listing unlock';
        cta = application.isApprovedSeller ? 'Open Dashboard →' : 'View Status';
        statusAccent = ext.accessiblePrimary;
        cardBg = ext.accentSoftBg;
        useOutlinedCta = false;
        break;
      case VendorApplicationStatus.rejected:
      case VendorApplicationStatus.suspended:
        title = 'Application Update';
        statusChipLabel = status == VendorApplicationStatus.suspended
            ? 'Suspended'
            : 'Rejected';
        subtitle = 'View Super Admin feedback & reapply criteria';
        cta = 'View Feedback';
        statusAccent = scheme.error;
        cardBg = scheme.error.withValues(alpha: isDark ? 0.12 : 0.06);
        useOutlinedCta = true;
        break;
      case VendorApplicationStatus.draft:
        title = 'Complete Vendor Application';
        statusChipLabel = 'Draft';
        subtitle = 'Draft saved • Finish remaining steps & submit KYC';
        cta = 'Continue →';
        statusAccent = ext.accessiblePrimary;
        cardBg = ext.accentSoftBg;
        useOutlinedCta = false;
        break;
      case VendorApplicationStatus.none:
        title = 'Sell on OjiKart';
        statusChipLabel = 'Partner';
        subtitle = 'Become a verified vendor & reach local shoppers';
        cta = 'Apply Now →';
        statusAccent = ext.accessiblePrimary;
        cardBg = ext.accentSoftBg;
        useOutlinedCta = false;
        break;
    }

    final statusFg = ensureAccessibleForeground(statusAccent, ext.cardBg);

    return Container(
      key: const Key('account_vendor_partner_card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: statusAccent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: statusAccent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  status == VendorApplicationStatus.rejected ||
                          status == VendorApplicationStatus.suspended
                      ? Icons.info_outline_rounded
                      : Icons.storefront_rounded,
                  color: statusAccent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: ext.heading,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: statusAccent.withValues(alpha: 0.3),
                    width: 0.6,
                  ),
                ),
                child: Text(
                  statusChipLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: statusFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: ext.mutedText, height: 1.35),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (useOutlinedCta)
                OutlinedButton(
                  key: const Key('account_vendor_cta_btn'),
                  onPressed: onOpenHubOrOnboarding,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: statusAccent,
                    side: BorderSide(
                      color: statusAccent.withValues(alpha: 0.6),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: Text(
                    cta,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                ElevatedButton(
                  key: const Key('account_vendor_cta_btn'),
                  onPressed: onOpenHubOrOnboarding,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        status == VendorApplicationStatus.submitted ||
                                status == VendorApplicationStatus.underReview ||
                                status == VendorApplicationStatus.actionRequired
                            ? ensureButtonAccentBg(statusAccent, isDark: isDark)
                            : ext.ctaBg,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: Text(
                    cta,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const Spacer(),
              if (status == VendorApplicationStatus.none ||
                  status == VendorApplicationStatus.rejected)
                TextButton(
                  onPressed: onOpenOnboarding,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: ext.accessiblePrimary,
                  ),
                  child: Text(
                    status == VendorApplicationStatus.rejected
                        ? 'Raise a Query'
                        : 'Have a question?',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuSectionCard extends StatelessWidget {
  const _MenuSectionCard({
    required this.section,
    required this.ext,
    required this.scheme,
    required this.hubCtrl,
    required this.themeCtrl,
    required this.onMenuTap,
  });

  final AccountMenuSectionModel section;
  final OjiKartThemeExtension ext;
  final ColorScheme scheme;
  final AccountHubController hubCtrl;
  final ThemeController themeCtrl;
  final ValueChanged<AccountMenuItemModel> onMenuTap;

  IconData _iconForKey(String key) {
    switch (key) {
      case 'location':
        return Icons.location_on_outlined;
      case 'payments':
        return Icons.account_balance_wallet_outlined;
      case 'local_offer':
        return Icons.local_offer_outlined;
      case 'card_giftcard':
        return Icons.card_giftcard_outlined;
      case 'notifications':
        return Icons.notifications_none_rounded;
      case 'palette':
        return Icons.palette_outlined;
      case 'gps':
        return Icons.my_location_rounded;
      case 'image':
        return Icons.high_quality_outlined;
      case 'language':
        return Icons.language_rounded;
      case 'help':
        return Icons.help_outline_rounded;
      case 'privacy':
        return Icons.shield_outlined;
      case 'share':
        return Icons.share_outlined;
      case 'info':
        return Icons.info_outline_rounded;
      default:
        return Icons.chevron_right_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              section.title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: ext.elevatedCardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ext.hairlineBorder),
            ),
            child: Column(
              children: [
                for (var i = 0; i < section.items.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      indent: 50,
                      color: ext.hairlineBorder,
                    ),
                  _buildRow(context, section.items[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, AccountMenuItemModel item) {
    Widget? trailing;
    final subtitle = item.subtitle;
    const rowPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 2);
    const rowDensity = VisualDensity(vertical: -1);
    final chevron = Icon(
      Icons.chevron_right_rounded,
      size: 20,
      color: ext.mutedText,
    );

    if (item.route == 'toggle_location') {
      return Obx(() {
        final enabled = hubCtrl.preferences.value.geolocationEnabled;
        return SwitchListTile(
          contentPadding: rowPadding,
          visualDensity: rowDensity,
          secondary: Icon(_iconForKey(item.iconKey), color: scheme.primary),
          title: Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: ext.mutedText),
          ),
          value: enabled,
          onChanged: (v) => hubCtrl.updatePreferences(
            hubCtrl.preferences.value.copyWith(geolocationEnabled: v),
          ),
        );
      });
    }

    if (item.route == 'theme_studio') {
      return Obx(() {
        final summary = themeCtrl.activeSummaryLabel;
        return ListTile(
          key: const Key('menu_theme_studio_row'),
          contentPadding: rowPadding,
          visualDensity: rowDensity,
          horizontalTitleGap: 12,
          leading: Icon(_iconForKey(item.iconKey), color: scheme.primary),
          title: Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: ext.accessiblePrimary),
          ),
          trailing: chevron,
          onTap: () => onMenuTap(item),
        );
      });
    }

    if (item.route == 'image_quality') {
      return Obx(() {
        final qLabel = hubCtrl.preferences.value.imageQualityMode.label;
        return ListTile(
          key: const Key('menu_image_quality_row'),
          contentPadding: rowPadding,
          visualDensity: rowDensity,
          horizontalTitleGap: 12,
          leading: Icon(_iconForKey(item.iconKey), color: scheme.primary),
          title: Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Text(
            'Current: $qLabel • ${item.subtitle}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: ext.mutedText),
          ),
          trailing: chevron,
          onTap: () => onMenuTap(item),
        );
      });
    }

    if (item.badgeText.isNotEmpty) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: ext.accentSoftBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              item.badgeText,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: ext.accessiblePrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 4),
          chevron,
        ],
      );
    } else {
      trailing = chevron;
    }

    return ListTile(
      contentPadding: rowPadding,
      visualDensity: rowDensity,
      horizontalTitleGap: 12,
      leading: Icon(_iconForKey(item.iconKey), color: scheme.primary),
      title: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: subtitle.isNotEmpty
          ? Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: ext.mutedText),
            )
          : null,
      trailing: trailing,
      onTap: () => onMenuTap(item),
    );
  }
}

class _AccountMenuSkeleton extends StatelessWidget {
  const _AccountMenuSkeleton({required this.ext});

  final OjiKartThemeExtension ext;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (_) => Container(
          height: 112,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: ext.elevatedCardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ext.hairlineBorder),
          ),
        ),
      ),
    );
  }
}
