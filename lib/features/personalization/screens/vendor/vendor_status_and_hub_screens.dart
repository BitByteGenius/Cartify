import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/features/personalization/controllers/vendor_onboarding_controller.dart';
import 'package:cartify/features/personalization/models/vendor_onboarding_models.dart';
import 'package:cartify/features/personalization/screens/vendor/vendor_application_wizard_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Displays live Super Admin approval status, timeline stages, Action Required
/// fix shortcuts, two-way Super Admin query thread, strict RBAC Seller Hub CTA,
/// and `kDebugMode`-only stage switcher.
class VendorApplicationStatusView extends StatelessWidget {
  const VendorApplicationStatusView({
    super.key,
    required this.controller,
    required this.config,
  });

  final VendorOnboardingController controller;
  final VendorOnboardingConfig config;

  @override
  Widget build(BuildContext context) {
    final ext = OjiKartThemeExtension.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Obx(() {
      final app = controller.application.value;
      final isActionReq = app.status == VendorApplicationStatus.actionRequired;
      final isRejected = app.status == VendorApplicationStatus.rejected;
      final isApproved = app.status == VendorApplicationStatus.approved;
      final canList = controller.canUnlockVendorHub;

      final badgeColor = switch (app.status) {
        VendorApplicationStatus.approved => scheme.primary,
        VendorApplicationStatus.actionRequired => const Color(0xFFD97706),
        VendorApplicationStatus.rejected ||
        VendorApplicationStatus.suspended =>
          scheme.error,
        _ => scheme.secondary,
      };

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Status Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ext.elevatedCardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ext.hairlineBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        app.status.displayLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: badgeColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (app.referenceCode.isNotEmpty)
                      Text(
                        'Ref ${app.referenceCode}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ext.mutedText,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  app.storeDisplayName.isNotEmpty
                      ? app.storeDisplayName
                      : app.legalBusinessName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                if (app.reviewerNote.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    app.reviewerNote,
                    style: TextStyle(fontSize: 13, color: ext.mutedText),
                  ),
                ],
                const SizedBox(height: 12),
                if (isApproved && canList)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('open_vendor_hub_btn'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                VendorHubScreen(controller: controller),
                          ),
                        );
                      },
                      icon: const Icon(Icons.storefront_rounded, size: 18),
                      label: const Text(
                        'Open Vendor Hub & List Products',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ext.ctaBg,
                        foregroundColor: ext.ctaFg,
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  )
                else if (isApproved && !canList)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ext.accentSoftBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Approved in principle. Product listing awaits final Super Admin RBAC activation.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: ext.accessiblePrimary,
                      ),
                    ),
                  )
                else if (isRejected && app.reapplyAfterDate.isNotEmpty)
                  Text(
                    'Eligible to reapply after: ${app.reapplyAfterDate}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: scheme.error,
                    ),
                  ),
              ],
            ),
          ),

          if (isActionReq) ...[
            const SizedBox(height: 14),
            Container(
              key: const Key('vendor_action_required_panel'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFD97706).withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFD97706),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Super Admin Requested Updates',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...app.requiredFixes.map(
                    (fix) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fix.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  fix.reason,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: ext.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            key: Key('vendor_fix_step_${fix.stepIndex}'),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => VendorApplicationWizardScreen(
                                    initialStep: fix.stepIndex,
                                  ),
                                ),
                              );
                            },
                            child: const Text('Fix Step ->'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      key: const Key('vendor_resubmit_btn'),
                      onPressed: () async {
                        final ok = await controller.submitFinalApplication();
                        if (ok) {
                          TLoaders.successSnackBar(
                            title: 'Resubmitted',
                            message:
                                'Your updated details are back with Super Admin.',
                          );
                        }
                      },
                      child: const Text('Resubmit to Super Admin'),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),
          Text(
            'Verification Timeline',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ext.elevatedCardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ext.hairlineBorder),
            ),
            child: Column(
              children: app.timeline.map((event) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        event.completed
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color:
                            event.completed ? scheme.primary : ext.mutedText,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              event.subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: ext.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (event.timestampLabel.isNotEmpty)
                        Text(
                          event.timestampLabel,
                          style: TextStyle(
                            fontSize: 11,
                            color: ext.mutedText,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 18),
          Text(
            'Super Admin Query Thread',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ext.elevatedCardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ext.hairlineBorder),
            ),
            child: Column(
              children: [
                if (app.queries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No messages yet. Ask our onboarding reviewer anytime.',
                      style: TextStyle(fontSize: 12.5, color: ext.mutedText),
                    ),
                  )
                else
                  ...app.queries.map((q) {
                    final fromAdmin = q.isFromSuperAdmin;
                    return Align(
                      alignment: fromAdmin
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        constraints: const BoxConstraints(maxWidth: 320),
                        decoration: BoxDecoration(
                          color: fromAdmin
                              ? scheme.surfaceContainerHighest
                              : ext.accentSoftBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${q.senderName} • ${q.createdAtLabel}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: ext.mutedText,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              q.message,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('vendor_query_input'),
                        controller: controller.queryInputCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Reply or ask Super Admin...',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      key: const Key('vendor_send_query_btn'),
                      onPressed: controller.isSendingQuery.value
                          ? null
                          : () => controller.sendQueryMessage(
                                controller.queryInputCtrl.text,
                              ),
                      icon: const Icon(Icons.send_rounded, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (kDebugMode) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ext.elevatedCardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ext.hairlineBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Debug Super Admin Stage Switcher (kDebugMode)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: ext.mutedText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      VendorApplicationStatus.submitted,
                      VendorApplicationStatus.underReview,
                      VendorApplicationStatus.actionRequired,
                      VendorApplicationStatus.approved,
                      VendorApplicationStatus.rejected,
                    ].map((st) {
                      return ActionChip(
                        label: Text(st.toApiValue()),
                        onPressed: () => controller.debugSwitchStatus(st),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    });
  }
}

/// Strict RBAC-gated Vendor Hub. Product listing controls unlock ONLY when
/// `controller.canUnlockVendorHub` (`status == approved && canListProducts`).
class VendorHubScreen extends StatelessWidget {
  const VendorHubScreen({super.key, required this.controller});

  final VendorOnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final ext = OjiKartThemeExtension.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('OjiKart Vendor Hub')),
      body: Obx(() {
        final app = controller.application.value;
        final unlocked = controller.canUnlockVendorHub;

        if (!unlocked) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 48,
                    color: scheme.error,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Seller Hub Locked',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Product listing unlocks only after Super Admin approval & RBAC seller activation (current status: ${app.status.displayLabel}).',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: ext.mutedText, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back to Application Status'),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          key: const Key('vendor_hub_unlocked_view'),
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ext.accentSoftBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primary,
                    foregroundColor: Colors.white,
                    child: const Icon(Icons.verified_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.storeDisplayName.isNotEmpty
                              ? app.storeDisplayName
                              : 'Verified Partner Store',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Approved Seller • Ref ${app.referenceCode}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: ext.accessiblePrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _VendorHubTile(
              icon: Icons.add_box_outlined,
              title: 'Catalog & Add Product',
              subtitle: 'Publish SKUs across your approved categories',
              onTap: () => TLoaders.customToast(
                message: 'Product catalog composer ready for ${app.storeDisplayName}',
              ),
            ),
            _VendorHubTile(
              icon: Icons.receipt_long_outlined,
              title: 'Store Orders & Dispatch',
              subtitle: 'Track live pickup & hyperlocal rider handoffs',
              onTap: () => TLoaders.customToast(
                message: 'Zero pending dispatch orders right now',
              ),
            ),
            _VendorHubTile(
              icon: Icons.account_balance_outlined,
              title: 'Settlements & Payouts',
              subtitle: 'Payout account ${app.maskedAccountNumber} (${app.bankName})',
              onTap: () => TLoaders.customToast(
                message: 'Weekly settlement schedule active',
              ),
            ),
            _VendorHubTile(
              icon: Icons.inventory_2_outlined,
              title: 'Inventory & Store Hours',
              subtitle: 'Sync stock counts and delivery cutoffs',
              onTap: () => TLoaders.customToast(
                message: 'Inventory sync enabled',
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _VendorHubTile extends StatelessWidget {
  const _VendorHubTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = OjiKartThemeExtension.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: ext.elevatedCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ext.hairlineBorder),
      ),
      child: ListTile(
        leading: Icon(icon, color: scheme.primary),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: ext.mutedText),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
