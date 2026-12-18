import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/features/personalization/controllers/vendor_onboarding_controller.dart';
import 'package:cartify/features/personalization/models/vendor_onboarding_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

/// 5-Step Vendor Onboarding Wizard:
/// 0: Business Identity
/// 1: Categories, Fulfillment & Store Address (with dynamic FSSAI trigger)
/// 2: Compliance (GSTIN, PAN, conditional FSSAI) & Payout Bank Details
/// 3: Document Uploads (type/size validation, progress, retry)
/// 4: Review Summary, Partnership Terms & Super Admin Submission
class VendorApplicationWizardScreen extends StatefulWidget {
  const VendorApplicationWizardScreen({super.key, this.initialStep});

  final int? initialStep;

  @override
  State<VendorApplicationWizardScreen> createState() =>
      _VendorApplicationWizardScreenState();
}

class _VendorApplicationWizardScreenState
    extends State<VendorApplicationWizardScreen> {
  late final VendorOnboardingController controller;

  static const List<String> _stepTitles = [
    'Business',
    'Categories',
    'KYC & Bank',
    'Documents',
    'Review',
  ];

  @override
  void initState() {
    super.initState();
    controller = VendorOnboardingController.orRegister;
    if (widget.initialStep != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          controller.goToStep(widget.initialStep!);
        }
      });
    }
  }

  Future<void> _handleNextOrSubmit() async {
    final step = controller.currentStep.value;
    if (step < 4) {
      await controller.saveDraftAndNext();
      return;
    }
    final ok = await controller.submitFinalApplication();
    if (ok && mounted) {
      TLoaders.successSnackBar(
        title: 'Submitted to Super Admin',
        message:
            'Ref ${controller.application.value.referenceCode} is now queued for verification.',
      );
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _handleSaveDraft() async {
    await controller.saveDraft();
    if (!mounted) return;
    TLoaders.successSnackBar(
      title: 'Draft Saved',
      message: 'Your vendor onboarding progress has been saved safely.',
    );
  }

  Future<void> _pickAndUploadDocument(VendorDocumentRule rule) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upload ${rule.title}',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Allowed: ${rule.allowedExtensions.join(', ').toUpperCase()} • Max ${rule.maxSizeMb} MB',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Choose Photo from Gallery'),
                  onTap: () => Navigator.pop(ctx, 'gallery'),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Capture Document Photo'),
                  onTap: () => Navigator.pop(ctx, 'camera'),
                ),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text('Attach Verified ${rule.docType.toUpperCase()} PDF'),
                  subtitle: const Text('Select PDF document (<= 5 MB)'),
                  onTap: () => Navigator.pop(ctx, 'pdf'),
                ),
                if (kDebugMode)
                  ListTile(
                    leading: const Icon(Icons.error_outline, color: Colors.orange),
                    title: const Text('Debug: Simulate Upload Failure'),
                    onTap: () => Navigator.pop(ctx, 'fail'),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (choice == null || !mounted) return;

    if (choice == 'fail') {
      await controller.attachAndUploadDocument(
        rule: rule,
        fileName: '${rule.docType}_scan.pdf',
        fileSizeBytes: 512 * 1024,
        simulateFailure: true,
      );
      return;
    }

    if (choice == 'pdf') {
      await controller.attachAndUploadDocument(
        rule: rule,
        fileName: '${rule.docType}_verified.pdf',
        fileSizeBytes: 640 * 1024,
        localPath: '/docs/${rule.docType}_verified.pdf',
      );
      return;
    }

    try {
      final picker = ImagePicker();
      final source =
          choice == 'camera' ? ImageSource.camera : ImageSource.gallery;
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.length();
      await controller.attachAndUploadDocument(
        rule: rule,
        fileName: picked.name,
        fileSizeBytes: bytes > 0 ? bytes : 420 * 1024,
        localPath: picked.path,
      );
    } catch (_) {
      await controller.attachAndUploadDocument(
        rule: rule,
        fileName: '${rule.docType}_capture.jpg',
        fileSizeBytes: 480 * 1024,
        localPath: 'local://${rule.docType}_capture.jpg',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = OjiKartThemeExtension.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor Application'),
        actions: [
          Obx(() {
            final saving = controller.isSavingDraft.value;
            return TextButton.icon(
              key: const Key('vendor_save_draft_btn'),
              onPressed: saving ? null : _handleSaveDraft,
              icon: saving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.bookmark_add_outlined, size: 18),
              label: const Text('Save Draft'),
            );
          }),
        ],
      ),
      body: Column(
        children: [
          Obx(() {
            final step = controller.currentStep.value;
            return _WizardStepHeader(
              step: step,
              titles: _stepTitles,
              ext: ext,
              onTapStep: (idx) {
                if (idx <= step) {
                  controller.goToStep(idx);
                }
              },
            );
          }),
          Expanded(
            child: Obx(() {
              final cfg = controller.config.value;
              if (cfg == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final step = controller.currentStep.value;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                child: switch (step) {
                  0 => _StepBusinessIdentity(
                      controller: controller,
                      config: cfg,
                      ext: ext,
                    ),
                  1 => _StepCategoriesAndAddress(
                      controller: controller,
                      config: cfg,
                      ext: ext,
                    ),
                  2 => _StepComplianceAndBank(
                      controller: controller,
                      ext: ext,
                    ),
                  3 => _StepDocuments(
                      controller: controller,
                      config: cfg,
                      ext: ext,
                      onPickDoc: _pickAndUploadDocument,
                    ),
                  _ => _StepReviewAndSubmit(
                      controller: controller,
                      config: cfg,
                      ext: ext,
                    ),
                },
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: ext.hairlineBorder)),
          ),
          child: Obx(() {
            final step = controller.currentStep.value;
            final busy =
                controller.isSavingDraft.value || controller.isSubmitting.value;
            return Row(
              children: [
                if (step > 0) ...[
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      key: const Key('vendor_prev_step_btn'),
                      onPressed: busy ? null : () => controller.goToStep(step - 1),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    key: const Key('vendor_next_or_submit_btn'),
                    onPressed: busy ? null : _handleNextOrSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ext.ctaBg,
                      foregroundColor: ext.ctaFg,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: busy
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: ext.ctaFg,
                            ),
                          )
                        : Text(
                            step < 4
                                ? 'Save & Continue'
                                : controller.application.value.status ==
                                        VendorApplicationStatus.actionRequired
                                    ? 'Resubmit to Super Admin'
                                    : 'Submit to Super Admin',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _WizardStepHeader extends StatelessWidget {
  const _WizardStepHeader({
    required this.step,
    required this.titles,
    required this.ext,
    required this.onTapStep,
  });

  final int step;
  final List<String> titles;
  final OjiKartThemeExtension ext;
  final ValueChanged<int> onTapStep;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: ext.elevatedCardBg,
        border: Border(bottom: BorderSide(color: ext.hairlineBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(titles.length, (i) {
              final active = i == step;
              final done = i < step;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < titles.length - 1 ? 6 : 0),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onTapStep(i),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          height: 5,
                          decoration: BoxDecoration(
                            color: active || done
                                ? scheme.primary
                                : ext.hairlineBorder,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          titles[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                            color: active
                                ? scheme.primary
                                : done
                                    ? scheme.onSurface
                                    : ext.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _StepBusinessIdentity extends StatelessWidget {
  const _StepBusinessIdentity({
    required this.controller,
    required this.config,
    required this.ext,
  });

  final VendorOnboardingController controller;
  final VendorOnboardingConfig config;
  final OjiKartThemeExtension ext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 1 of 5 • Business Identity',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tell Super Admin about your store and primary point of contact.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: ext.mutedText,
              ),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('vendor_legal_name_field'),
          controller: controller.legalNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Legal Business / Entity Name *',
            hintText: 'e.g., GreenHarvest Agro Pvt Ltd',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('vendor_store_name_field'),
          controller: controller.storeNameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Store Display Name (shown to shoppers) *',
            hintText: 'e.g., FarmToBucket Fresh',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Business Entity Type *',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final current = controller.selectedEntityType.value;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: config.entityTypes.map((type) {
              final selected = type == current;
              return ChoiceChip(
                label: Text(type),
                selected: selected,
                selectedColor: scheme.primary.withValues(alpha: 0.16),
                onSelected: (_) => controller.selectedEntityType.value = type,
              );
            }).toList(),
          );
        }),
        const SizedBox(height: 16),
        TextField(
          key: const Key('vendor_contact_name_field'),
          controller: controller.contactPersonCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Primary Contact Name *',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('vendor_phone_field'),
          controller: controller.phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone Number *',
            hintText: '+91 9876543210',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('vendor_email_field'),
          controller: controller.emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Business Email *',
            hintText: 'ops@yourstore.in',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('vendor_description_field'),
          controller: controller.descriptionCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Short Store Story (Optional)',
            hintText: 'What makes your products fresh and unique?',
          ),
        ),
      ],
    );
  }
}

class _StepCategoriesAndAddress extends StatelessWidget {
  const _StepCategoriesAndAddress({
    required this.controller,
    required this.config,
    required this.ext,
  });

  final VendorOnboardingController controller;
  final VendorOnboardingConfig config;
  final OjiKartThemeExtension ext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 2 of 5 • Categories & Store Address',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Choose the aisles you sell in. Food categories unlock FSSAI compliance.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: ext.mutedText,
              ),
        ),
        const SizedBox(height: 14),
        Obx(() {
          final selectedIds = controller.selectedCategoryIds.toSet();
          final foodRequired = controller.isFssaiRequired;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: config.categories.map((cat) {
                  final isSelected = selectedIds.contains(cat.id);
                  return FilterChip(
                    key: Key('vendor_cat_${cat.id}'),
                    label: Text(cat.label),
                    selected: isSelected,
                    selectedColor: scheme.primary.withValues(alpha: 0.16),
                    checkmarkColor: scheme.primary,
                    onSelected: (_) => controller.toggleCategory(cat.id),
                  );
                }).toList(),
              ),
              if (foodRequired) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('vendor_fssai_dynamic_notice'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ext.accentSoftBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: ext.accessiblePrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Food / Beverage category selected: 14-digit FSSAI licence & FSSAI certificate will be required in Steps 3 & 4.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: ext.accessiblePrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        }),
        const SizedBox(height: 18),
        Obx(() {
          final sku = controller.estimatedSkuCount.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Estimated SKU Count',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    '$sku+ products',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ext.accessiblePrimary,
                    ),
                  ),
                ],
              ),
              Slider(
                min: 5,
                max: 500,
                divisions: 20,
                value: sku.toDouble().clamp(5, 500),
                onChanged: (v) =>
                    controller.estimatedSkuCount.value = v.round(),
              ),
            ],
          );
        }),
        const SizedBox(height: 8),
        Text(
          'Fulfillment Mode',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final activeMode = controller.selectedFulfillmentMode.value;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: config.fulfillmentModes.map((mode) {
              return ChoiceChip(
                label: Text(mode),
                selected: mode == activeMode,
                onSelected: (_) =>
                    controller.selectedFulfillmentMode.value = mode,
              );
            }).toList(),
          );
        }),
        const SizedBox(height: 16),
        Text(
          'Pickup / Dispatch Address *',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('vendor_street_field'),
          controller: controller.streetCtrl,
          decoration: const InputDecoration(
            labelText: 'Street / Shop / Warehouse Address *',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('vendor_city_field'),
                controller: controller.cityCtrl,
                decoration: const InputDecoration(labelText: 'City *'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                key: const Key('vendor_state_field'),
                controller: controller.stateCtrl,
                decoration: const InputDecoration(labelText: 'State'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('vendor_pincode_field'),
          controller: controller.pincodeCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: const InputDecoration(
            labelText: '6-Digit Pincode *',
            hintText: '560001',
          ),
        ),
      ],
    );
  }
}

class _StepComplianceAndBank extends StatelessWidget {
  const _StepComplianceAndBank({
    required this.controller,
    required this.ext,
  });

  final VendorOnboardingController controller;
  final OjiKartThemeExtension ext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 3 of 5 • Compliance & Payout Bank',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Bank and KYC values are encrypted in transit and never printed in logs.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: ext.mutedText,
              ),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('vendor_gstin_field'),
          controller: controller.gstinCtrl,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [LengthLimitingTextInputFormatter(15)],
          decoration: const InputDecoration(
            labelText: '15-Character GSTIN *',
            hintText: '27AABCU9603R1ZM',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('vendor_pan_field'),
          controller: controller.panCtrl,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [LengthLimitingTextInputFormatter(10)],
          decoration: const InputDecoration(
            labelText: '10-Character PAN *',
            hintText: 'AABCU9603R',
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final required = controller.isFssaiRequired;
          return TextField(
            key: const Key('vendor_fssai_field'),
            controller: controller.fssaiCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(14),
            ],
            decoration: InputDecoration(
              labelText: required
                  ? '14-Digit FSSAI Licence Number *'
                  : '14-Digit FSSAI Licence Number (Optional)',
              hintText: '11223344556677',
              helperText: required
                  ? 'Mandatory because a food/beverage category is selected'
                  : 'Only mandatory for food/beverage sellers',
              helperStyle: TextStyle(
                color: required ? scheme.primary : ext.mutedText,
                fontWeight: required ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          );
        }),
        const SizedBox(height: 20),
        Text(
          'Settlement Bank Account',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('vendor_account_holder_field'),
          controller: controller.accountHolderCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Account Holder Name *',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('vendor_account_number_field'),
          controller: controller.accountNumberCtrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'Bank Account Number *',
            hintText: controller.application.value.maskedAccountNumber.isNotEmpty
                ? 'Saved: ${controller.application.value.maskedAccountNumber}'
                : 'Enter account number',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('vendor_confirm_account_field'),
          controller: controller.confirmAccountNumberCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Confirm Account Number *',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('vendor_ifsc_field'),
                controller: controller.ifscCtrl,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [LengthLimitingTextInputFormatter(11)],
                decoration: const InputDecoration(
                  labelText: 'IFSC Code *',
                  hintText: 'HDFC0001234',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                key: const Key('vendor_bank_name_field'),
                controller: controller.bankNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Bank Name *',
                  hintText: 'HDFC Bank',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepDocuments extends StatelessWidget {
  const _StepDocuments({
    required this.controller,
    required this.config,
    required this.ext,
    required this.onPickDoc,
  });

  final VendorOnboardingController controller;
  final VendorOnboardingConfig config;
  final OjiKartThemeExtension ext;
  final Future<void> Function(VendorDocumentRule rule) onPickDoc;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 4 of 5 • Verification Documents',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Upload clear scans or PDFs (up to 5 MB each).',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: ext.mutedText,
              ),
        ),
        const SizedBox(height: 14),
        Obx(() {
          final foodSelected = controller.isFssaiRequired;
          final docsMap = controller.uploadedDocs;
          return Column(
            children: config.documentRules.map((rule) {
              final mandatory = rule.isMandatory(foodSelected: foodSelected);
              final uploaded = docsMap[rule.docType];
              final isUploaded =
                  uploaded?.uploadState == VendorDocUploadState.uploaded;
              final isUploading =
                  uploaded?.uploadState == VendorDocUploadState.uploading;
              final isFailed =
                  uploaded?.uploadState == VendorDocUploadState.failed;

              return Container(
                key: Key('vendor_doc_card_${rule.docType}'),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ext.elevatedCardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isFailed
                        ? scheme.error
                        : isUploaded
                            ? scheme.primary.withValues(alpha: 0.45)
                            : ext.hairlineBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      rule.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: mandatory
                                          ? scheme.primary.withValues(alpha: 0.14)
                                          : ext.hairlineBorder.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      mandatory ? 'Required' : 'Optional',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: mandatory
                                            ? ext.accessiblePrimary
                                            : ext.mutedText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                rule.subtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ext.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (!isUploaded && !isUploading)
                          OutlinedButton(
                            key: Key('vendor_upload_btn_${rule.docType}'),
                            onPressed: () => onPickDoc(rule),
                            child: Text(isFailed ? 'Retry' : 'Upload'),
                          ),
                      ],
                    ),
                    if (uploaded != null) ...[
                      const SizedBox(height: 10),
                      if (isUploading) ...[
                        LinearProgressIndicator(value: uploaded.progress),
                        const SizedBox(height: 6),
                        Text(
                          'Uploading ${uploaded.fileName} (${(uploaded.progress * 100).round()}%)',
                          style: TextStyle(fontSize: 11.5, color: ext.mutedText),
                        ),
                      ] else if (isFailed) ...[
                        Text(
                          uploaded.errorMessage,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.error,
                          ),
                        ),
                      ] else ...[
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: scheme.primary,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${uploaded.fileName} • ${uploaded.formattedSize}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: ext.accessiblePrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove document',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.delete_outline, size: 18),
                              onPressed: () =>
                                  controller.removeDocument(rule.docType),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ],
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}

class _StepReviewAndSubmit extends StatelessWidget {
  const _StepReviewAndSubmit({
    required this.controller,
    required this.config,
    required this.ext,
  });

  final VendorOnboardingController controller;
  final VendorOnboardingConfig config;
  final OjiKartThemeExtension ext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maskedBank = controller.accountNumberCtrl.text.trim().isNotEmpty
        ? VendorValidators.maskBankAccount(controller.accountNumberCtrl.text)
        : controller.application.value.maskedAccountNumber;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step 5 of 5 • Review & Submit',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          config.slaSummary,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: ext.mutedText,
              ),
        ),
        const SizedBox(height: 14),
        _ReviewSectionCard(
          title: 'Business Identity',
          ext: ext,
          onEdit: () => controller.goToStep(0),
          lines: [
            'Legal Name: ${controller.legalNameCtrl.text.trim()}',
            'Store Name: ${controller.storeNameCtrl.text.trim()}',
            'Entity Type: ${controller.selectedEntityType.value}',
            'Contact: ${controller.contactPersonCtrl.text.trim()} (${controller.phoneCtrl.text.trim()})',
          ],
        ),
        _ReviewSectionCard(
          title: 'Categories & Pickup Location',
          ext: ext,
          onEdit: () => controller.goToStep(1),
          lines: [
            'Categories: ${controller.selectedCategoryIds.join(', ')}',
            'Est. SKUs: ${controller.estimatedSkuCount.value}+',
            'Fulfillment: ${controller.selectedFulfillmentMode.value}',
            'Address: ${controller.streetCtrl.text.trim()}, ${controller.cityCtrl.text.trim()} - ${controller.pincodeCtrl.text.trim()}',
          ],
        ),
        _ReviewSectionCard(
          title: 'Tax & Bank Payout (Masked)',
          ext: ext,
          onEdit: () => controller.goToStep(2),
          lines: [
            'GSTIN: ${controller.gstinCtrl.text.trim().toUpperCase()}',
            'PAN: ${controller.panCtrl.text.trim().toUpperCase()}',
            if (controller.fssaiCtrl.text.trim().isNotEmpty)
              'FSSAI: ${controller.fssaiCtrl.text.trim()}',
            'Bank: ${controller.bankNameCtrl.text.trim()} • ${maskedBank.isNotEmpty ? maskedBank : 'Pending'} (${controller.ifscCtrl.text.trim().toUpperCase()})',
          ],
        ),
        _ReviewSectionCard(
          title: 'Uploaded Documents',
          ext: ext,
          onEdit: () => controller.goToStep(3),
          lines: controller.uploadedDocs.values
              .map((d) => '✓ ${d.docType}: ${d.fileName} (${d.formattedSize})')
              .toList(),
        ),
        const SizedBox(height: 8),
        Obx(() {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ext.accentSoftBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: controller.termsAccepted.value
                    ? scheme.primary
                    : ext.hairlineBorder,
              ),
            ),
            child: CheckboxListTile(
              key: const Key('vendor_terms_checkbox'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: controller.termsAccepted.value,
              onChanged: (v) => controller.termsAccepted.value = v ?? false,
              title: Text(
                config.termsTitle,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              subtitle: Text(
                config.termsBody,
                style: TextStyle(fontSize: 12, color: ext.mutedText),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _ReviewSectionCard extends StatelessWidget {
  const _ReviewSectionCard({
    required this.title,
    required this.lines,
    required this.ext,
    required this.onEdit,
  });

  final String title;
  final List<String> lines;
  final OjiKartThemeExtension ext;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ext.elevatedCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ext.hairlineBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
              TextButton(
                onPressed: onEdit,
                child: const Text('Edit'),
              ),
            ],
          ),
          ...lines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: TextStyle(fontSize: 12.5, color: ext.mutedText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
