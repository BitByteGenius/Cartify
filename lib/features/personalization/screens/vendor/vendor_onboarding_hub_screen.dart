import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/features/personalization/controllers/vendor_onboarding_controller.dart';
import 'package:cartify/features/personalization/models/vendor_onboarding_models.dart';
import 'package:cartify/features/personalization/screens/vendor/vendor_application_wizard_screen.dart';
import 'package:cartify/features/personalization/screens/vendor/vendor_status_and_hub_screens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Entry Hub for "Sell on OjiKart":
/// - Shows benefits, 4-step Super Admin verification roadmap, `Start Vendor
///   Application` CTA, and `Raise a Query / Request Callback` inquiry form
/// - Routes straight to live Status Timeline & Query Thread if already applied
class VendorOnboardingHubScreen extends StatelessWidget {
  const VendorOnboardingHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = VendorOnboardingController.orRegister;
    final ext = OjiKartThemeExtension.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sell on OjiKart')),
      body: Obx(() {
        final loading = controller.isLoading.value;
        final hasErr = controller.hasError.value;
        final cfg = controller.config.value;
        final app = controller.application.value;

        if (loading && cfg == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (hasErr && cfg == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(controller.errorMessage.value),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () =>
                        controller.loadOnboardingData(forceRefresh: true),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (cfg == null) return const SizedBox.shrink();

        if (app.status.hasSubmittedApplication) {
          return VendorApplicationStatusView(
            controller: controller,
            config: cfg,
          );
        }

        return SafeArea(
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
                    // Hero Banner
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: ext.heroGradient,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'PARTNER PROGRAM',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            cfg.heroTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            cfg.heroSubtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (final b in cfg.benefits)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      b,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Roadmap
                    Text(
                      'How Super Admin Approval Works',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: ext.heading,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: ext.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: ext.hairline, width: 0.9),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < cfg.roadmapSteps.length; i++) ...[
                            if (i > 0)
                              Divider(
                                color: ext.hairline,
                                height: 18,
                                thickness: 0.6,
                              ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: ext.successTint,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${cfg.roadmapSteps[i].step}',
                                    style: TextStyle(
                                      color: ext.accent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cfg.roadmapSteps[i].title,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: ext.heading,
                                        ),
                                      ),
                                      Text(
                                        cfg.roadmapSteps[i].subtitle,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: ext.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Primary CTA
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        key: const Key('vendor_start_app_btn'),
                        onPressed: () => Get.to(
                          () => const VendorApplicationWizardScreen(),
                        ),
                        child: Text(
                          app.status == VendorApplicationStatus.draft
                              ? 'Resume Draft Application'
                              : 'Start Vendor Application',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Pre-application Inquiry CTA
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        key: const Key('vendor_raise_inquiry_btn'),
                        onPressed: () => _showInquirySheet(
                          context,
                          controller: controller,
                          ext: ext,
                        ),
                        icon: const Icon(Icons.support_agent_rounded, size: 18),
                        label: const Text('Raise a Query / Request Callback'),
                      ),
                    ),

                    if (controller.lastInquiry.value != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        key: const Key('vendor_last_inquiry_banner'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: ext.successTint,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: ext.accent.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          'Inquiry ${controller.lastInquiry.value!.ticketId} sent to Super Admin (${controller.lastInquiry.value!.status}).',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: ext.heading,
                          ),
                        ),
                      ),
                    ],

                    if (kDebugMode) ...[
                      const SizedBox(height: 20),
                      _DebugMockStatusBar(controller: controller, ext: ext),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

Future<void> _showInquirySheet(
  BuildContext context, {
  required VendorOnboardingController controller,
  required OjiKartThemeExtension ext,
}) async {
  final nameCtrl = TextEditingController(text: controller.contactPersonCtrl.text);
  final phoneCtrl = TextEditingController(text: controller.phoneCtrl.text);
  final bizCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final msgCtrl = TextEditingController();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ext.cardBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      final inset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + inset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ask Super Admin Team',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: ext.heading,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Have a question before applying? Submit an inquiry ticket.',
                style: TextStyle(fontSize: 12.5, color: ext.muted),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('vendor_inq_name'),
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Your Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('vendor_inq_phone'),
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile Number'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('vendor_inq_biz'),
                      controller: bizCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Business Type'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      key: const Key('vendor_inq_city'),
                      controller: cityCtrl,
                      decoration: const InputDecoration(labelText: 'City'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('vendor_inq_msg'),
                controller: msgCtrl,
                maxLines: 3,
                decoration:
                    const InputDecoration(labelText: 'Your Question / Query'),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  key: const Key('vendor_inq_submit_btn'),
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty ||
                        msgCtrl.text.trim().isEmpty) {
                      return;
                    }
                    final created = await controller.submitGeneralInquiry(
                      name: nameCtrl.text,
                      phone: phoneCtrl.text,
                      businessType: bizCtrl.text.isEmpty
                          ? 'General Grocery'
                          : bizCtrl.text,
                      city: cityCtrl.text,
                      message: msgCtrl.text,
                    );
                    if (!sheetCtx.mounted) return;
                    Navigator.of(sheetCtx).pop();
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      SnackBar(
                        content: Text(
                          'Inquiry ${created.ticketId} submitted to Super Admin',
                        ),
                      ),
                    );
                  },
                  child: const Text('Submit Inquiry'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  nameCtrl.dispose();
  phoneCtrl.dispose();
  bizCtrl.dispose();
  cityCtrl.dispose();
  msgCtrl.dispose();
}

class _DebugMockStatusBar extends StatelessWidget {
  const _DebugMockStatusBar({
    required this.controller,
    required this.ext,
  });

  final VendorOnboardingController controller;
  final OjiKartThemeExtension ext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ext.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ext.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'QA / Debug Mock Super Admin State Switcher',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: ext.muted,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final st in const [
                VendorApplicationStatus.underReview,
                VendorApplicationStatus.actionRequired,
                VendorApplicationStatus.approved,
                VendorApplicationStatus.rejected,
              ])
                ActionChip(
                  label: Text(st.displayLabel, style: const TextStyle(fontSize: 11)),
                  onPressed: () => controller.debugSwitchStatus(st),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
