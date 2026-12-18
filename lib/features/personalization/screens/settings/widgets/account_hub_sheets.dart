import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/features/authentication/screens/login/oji_kart_login_screen.dart';
import 'package:cartify/features/personalization/controllers/account_hub_controller.dart';
import 'package:cartify/features/personalization/models/account_hub_models.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Edit Profile sheet (Name, Email, DOB, read-only verified phone).
Future<void> showEditProfileSheet(
  BuildContext context,
  AccountHubController controller,
) async {
  final p = controller.profile.value;
  final nameCtrl = TextEditingController(text: p?.name ?? '');
  final emailCtrl = TextEditingController(text: p?.email ?? '');
  final dobCtrl = TextEditingController(text: p?.dob ?? '');

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final ext = OjiKartThemeExtension.of(ctx);
      final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + bottomInset),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.uiLabels.value.editProfileTitle,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 14),
                TextField(
                  key: const Key('edit_profile_name_field'),
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Full Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('edit_profile_email_field'),
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Address'),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('edit_profile_dob_field'),
                  controller: dobCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth (Optional)',
                    hintText: 'DD/MM/YYYY',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: Obx(() {
                    final saving = controller.isUpdatingProfile.value;
                    return ElevatedButton(
                      key: const Key('edit_profile_save_btn'),
                      onPressed: saving
                          ? null
                          : () async {
                              if (nameCtrl.text.trim().length < 2) {
                                TLoaders.warningSnackBar(
                                  title: 'Invalid Name',
                                  message: 'Please enter at least 2 characters.',
                                );
                                return;
                              }
                              await controller.updateProfileDetails(
                                name: nameCtrl.text.trim(),
                                email: emailCtrl.text.trim(),
                                dob: dobCtrl.text.trim(),
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ext.ctaBg,
                        foregroundColor: ext.ctaFg,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: saving
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: ext.ctaFg,
                              ),
                            )
                          : const Text(
                              'Save Changes',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  nameCtrl.dispose();
  emailCtrl.dispose();
  dobCtrl.dispose();
}

/// Shopper Payments & Refunds sheet (replaces buyer "Bank Account").
Future<void> showPaymentsAndRefundsSheet(
  BuildContext context,
  AccountHubController controller,
) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final ext = OjiKartThemeExtension.of(ctx);
      final scheme = Theme.of(ctx).colorScheme;
      final methods = controller.savedPayments;
      final wallet = controller.profile.value?.formattedWallet ?? '₹0';
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.uiLabels.value.paymentsTitle,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ext.accentSoftBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      color: ext.accessiblePrimary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'OjiKart Cash & Instant Refunds',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            'Cancelled/returned order refunds credit here instantly.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: ext.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      wallet,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: ext.accessiblePrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Saved UPI & Cards',
                style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              ...methods.map((m) {
                final primary = m['isDefault'] == true;
                final isUpi = '${m['type'] ?? ''}'.toLowerCase() == 'upi';
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ext.elevatedCardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ext.hairlineBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isUpi
                            ? Icons.qr_code_2_rounded
                            : Icons.credit_card_rounded,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${m['title'] ?? m['label'] ?? ''}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              '${m['subtitle'] ?? ''}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: ext.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (primary)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: ext.accentSoftBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Primary',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: ext.accessiblePrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}

/// Coupons & Referral Rewards sheet.
Future<void> showCouponsRewardsSheet(
  BuildContext context,
  AccountHubController controller,
) async {
  const sampleCode = 'OJIFRESH50';
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final ext = OjiKartThemeExtension.of(ctx);
      final p = controller.profile.value;
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Coupons & OjiKart Rewards',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                '${p?.activeCouponsCount ?? 0} active coupons available • Wallet ${p?.formattedWallet ?? '₹0'}',
                style: TextStyle(fontSize: 12.5, color: ext.mutedText),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ext.accentSoftBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Theme.of(ctx).colorScheme.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sampleCode,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                              color: ext.accessiblePrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Flat ₹50 OFF on fresh groceries above ₹399',
                            style: TextStyle(fontSize: 12, color: ext.mutedText),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        Clipboard.setData(const ClipboardData(text: sampleCode));
                        TLoaders.customToast(message: 'Copied $sampleCode');
                      },
                      child: const Text('Copy'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Notification inbox / alerts sheet opened by the Account top-bar Bell icon,
/// with quick access to granular notification channel toggles.
Future<void> showNotificationsInboxSheet(
  BuildContext context,
  AccountHubController controller,
) async {
  final cfg = AppConfigController.orRegister.config.value;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final ext = OjiKartThemeExtension.of(ctx);
      final scheme = Theme.of(ctx).colorScheme;
      final alerts = [
        (
          title: 'Flat ₹50 OFF on Fresh Produce',
          body: 'Use code OJIFRESH50 at checkout on baskets above ₹399.',
          time: 'Today',
          icon: Icons.local_offer_outlined,
        ),
        (
          title: '${cfg.appName} Wallet Active',
          body:
              'Instant refunds and cashback settle directly into OjiKart Cash.',
          time: 'Yesterday',
          icon: Icons.account_balance_wallet_outlined,
        ),
      ];
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Notifications',
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      showNotificationPreferencesSheet(context, controller);
                    },
                    icon: const Icon(Icons.tune_rounded, size: 16),
                    label: const Text('Preferences'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...alerts.map(
                (a) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ext.elevatedCardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ext.hairlineBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: ext.accentSoftBg,
                        child: Icon(a.icon, size: 18, color: scheme.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    a.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                Text(
                                  a.time,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: ext.mutedText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              a.body,
                              style: TextStyle(
                                fontSize: 12,
                                color: ext.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Notification channels sheet.
Future<void> showNotificationPreferencesSheet(
  BuildContext context,
  AccountHubController controller,
) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Obx(() {
            final prefs = controller.preferences.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.uiLabels.value.notificationsTitle,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Order Status & Rider Alerts'),
                  subtitle: const Text('Live pickup and doorstep ETA updates'),
                  value: prefs.orderAlerts,
                  onChanged: (v) => controller.updatePreferences(
                    prefs.copyWith(orderAlerts: v),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Push Notifications'),
                  value: prefs.pushNotifications,
                  onChanged: (v) => controller.updatePreferences(
                    prefs.copyWith(pushNotifications: v),
                  ),
                ),
                SwitchListTile(
                  title: const Text('WhatsApp Delivery Updates'),
                  value: prefs.whatsappUpdates,
                  onChanged: (v) => controller.updatePreferences(
                    prefs.copyWith(whatsappUpdates: v),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Deals, Combos & Price Drops'),
                  value: prefs.promoAlerts,
                  onChanged: (v) => controller.updatePreferences(
                    prefs.copyWith(promoAlerts: v),
                  ),
                ),
              ],
            );
          }),
        ),
      );
    },
  );
}

/// Image Quality / Data Saver sheet wired directly to `memCacheWidth`.
Future<void> showImageQualitySheet(
  BuildContext context,
  AccountHubController controller,
) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Obx(() {
            final active = controller.preferences.value.imageQualityMode;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Image Quality & Data Saver',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Controls image decode resolution (`memCacheWidth`) across product grids.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 8),
                ...ImageQualityMode.values.map((mode) {
                  final subtitle = switch (mode) {
                    ImageQualityMode.auto => 'Balanced sharpness & memory usage',
                    ImageQualityMode.hd => 'Crisp high-DPI thumbnails',
                    ImageQualityMode.dataSaver => 'Saves mobile data & lowers RAM',
                  };
                  final selected = mode == active;
                  final scheme = Theme.of(ctx).colorScheme;
                  final ext = OjiKartThemeExtension.of(ctx);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: selected ? ext.accentSoftBg : ext.elevatedCardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? scheme.primary : ext.hairlineBorder,
                      ),
                    ),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: selected ? scheme.primary : ext.mutedText,
                      ),
                      title: Text(
                        mode.label,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(subtitle),
                      onTap: () {
                        controller.setImageQuality(mode);
                        Navigator.pop(ctx);
                      },
                    ),
                  );
                }),
              ],
            );
          }),
        ),
      );
    },
  );
}

/// Help Center, FAQs & Support Ticket creation.
Future<void> showHelpAndSupportSheet(
  BuildContext context,
  AccountHubController controller,
) async {
  final subjectCtrl = TextEditingController();
  final msgCtrl = TextEditingController();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final ext = OjiKartThemeExtension.of(ctx);
      final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
      return SafeArea(
        top: false,
        child: DraggableScrollableSheet(
          initialChildSize: 0.78,
          maxChildSize: 0.92,
          minChildSize: 0.5,
          expand: false,
          builder: (_, scrollCtrl) {
            return ListView(
              controller: scrollCtrl,
              padding: EdgeInsets.fromLTRB(16, 4, 16, 20 + bottomInset),
              children: [
                Text(
                  'Help & Support',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Quick Answers',
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                ...controller.faqs.map(
                  (faq) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ExpansionTile(
                      title: Text(
                        faq.question,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          child: Text(
                            faq.answer,
                            style: TextStyle(fontSize: 12.5, color: ext.mutedText),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Raise a Support Ticket',
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: subjectCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Subject *',
                    hintText: 'e.g., Missing item or refund status',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: msgCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Describe your issue *',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    if (subjectCtrl.text.trim().isEmpty ||
                        msgCtrl.text.trim().isEmpty) {
                      TLoaders.warningSnackBar(
                        title: 'Required',
                        message: 'Enter a subject and details.',
                      );
                      return;
                    }
                    final created = await controller.submitSupportTicket(
                      subject: subjectCtrl.text.trim(),
                      message: msgCtrl.text.trim(),
                    );
                    if (ctx.mounted) {
                      TLoaders.successSnackBar(
                        title: 'Ticket ${created.id}',
                        message: 'Support team will respond shortly.',
                      );
                      Navigator.pop(ctx);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ext.ctaBg,
                    foregroundColor: ext.ctaFg,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Submit Support Ticket'),
                ),
              ],
            );
          },
        ),
      );
    },
  );

  subjectCtrl.dispose();
  msgCtrl.dispose();
}

/// Play-compliant Account Privacy + OTP-verified Delete Account sheet.
Future<void> showAccountPrivacyAndDeleteSheet(
  BuildContext context,
  AccountHubController controller,
) async {
  final otpCtrl = TextEditingController(text: '');
  final reasonCtrl = TextEditingController(text: '');

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final ext = OjiKartThemeExtension.of(ctx);
      final scheme = Theme.of(ctx).colorScheme;
      final cfg = AppConfigController.orRegister.config.value;
      final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;

      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 20 + bottomInset),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.uiLabels.value.privacyTitle,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'You control your OjiKart data. Request permanent account deletion below or via our web portal.',
                  style: TextStyle(fontSize: 12.5, color: ext.mutedText),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.open_in_new_rounded, color: scheme.primary),
                  title: const Text(
                    'Web Account Deletion Portal',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    cfg.webDeletionUrl,
                    style: TextStyle(fontSize: 11.5, color: ext.mutedText),
                  ),
                  onTap: () {
                    final uri = Uri.tryParse(cfg.webDeletionUrl);
                    if (uri != null) {
                      launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  controller.uiLabels.value.deleteAccountTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: scheme.error,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fresh OTP verification is required to revoke your sessions and queue account deletion.',
                  style: TextStyle(fontSize: 12, color: ext.mutedText),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('delete_account_otp_field'),
                  controller: otpCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Enter 6-digit OTP *',
                    hintText: 'Use 123456 in mock mode',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('delete_account_reason_field'),
                  controller: reasonCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Reason (Optional)',
                  ),
                ),
                const SizedBox(height: 14),
                Obx(() {
                  final deleting = controller.isDeletingAccount.value;
                  return SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      key: const Key('confirm_delete_account_btn'),
                      onPressed: deleting
                          ? null
                          : () async {
                              if (otpCtrl.text.trim().length < 4) {
                                TLoaders.warningSnackBar(
                                  title: 'OTP Required',
                                  message: 'Enter a valid verification OTP.',
                                );
                                return;
                              }
                              final res = await controller.requestAccountDeletion(
                                otpCode: otpCtrl.text.trim(),
                                reason: reasonCtrl.text.trim(),
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              await showDialog<void>(
                                context: context,
                                builder: (dCtx) => AlertDialog(
                                  title: Text('Deletion Scheduled (${res.referenceId})'),
                                  content: Text(
                                    '${res.deletionTimeline}\n\n${res.retainedNotice}',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(dCtx);
                                        Get.offAll(() => const OjiKartLoginScreen());
                                      },
                                      child: const Text('Done'),
                                    ),
                                  ],
                                ),
                              );
                            },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: scheme.error,
                        side: BorderSide(color: scheme.error),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: deleting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Verify OTP & Delete Account',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      );
    },
  );

  otpCtrl.dispose();
  reasonCtrl.dispose();
}

/// Terms, Privacy & dynamic version info sourced from AppConfig.
Future<void> showAboutOjiKartDialog(BuildContext context) async {
  final cfg = AppConfigController.orRegister.config.value;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('${cfg.appName} v${cfg.appVersionLabel}'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(cfg.appTagline),
            const SizedBox(height: 12),
            Text(
              cfg.termsTitle,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(cfg.termsBody, style: const TextStyle(fontSize: 12.5)),
            const SizedBox(height: 12),
            Text(
              cfg.privacyTitle,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(cfg.privacyBody, style: const TextStyle(fontSize: 12.5)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

/// Strictly `kDebugMode`-only developer utilities dialog (hidden in release).
Future<void> showDebugToolsDialog(
  BuildContext context,
  AccountHubController controller,
) async {
  if (!kDebugMode) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Debug Tools (kDebugMode)'),
      content: const Text(
        'Refresh mock Account Hub & Vendor Onboarding state from local fixtures.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: () async {
            await controller.loadAccountHub(forceRefresh: true);
            if (ctx.mounted) Navigator.pop(ctx);
          },
          child: const Text('Reload Mock Hub'),
        ),
      ],
    ),
  );
}
