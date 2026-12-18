import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/vendor_onboarding_repository.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/personalization/models/vendor_onboarding_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// GetX controller powering the "Sell on OjiKart" Vendor Onboarding Wizard,
/// Super Admin verification status timeline, two-way query thread, and strict
/// RBAC Seller Hub unlock.
class VendorOnboardingController extends GetxController {
  VendorOnboardingController({VendorOnboardingRepository? repository})
      : _repository = repository ?? VendorOnboardingRepositoryProvider.create();

  static VendorOnboardingController get instance => Get.find();

  static VendorOnboardingController get orRegister =>
      Get.isRegistered<VendorOnboardingController>()
          ? Get.find<VendorOnboardingController>()
          : Get.put(VendorOnboardingController());

  final VendorOnboardingRepository _repository;

  final Rx<VendorOnboardingConfig?> config = Rx<VendorOnboardingConfig?>(null);
  final Rx<VendorApplicationModel> application =
      const VendorApplicationModel().obs;
  final Rx<VendorInquiryModel?> lastInquiry = Rx<VendorInquiryModel?>(null);

  final RxInt currentStep = 0.obs;
  final RxList<String> selectedCategoryIds = <String>[].obs;
  final RxInt estimatedSkuCount = 25.obs;
  final RxString selectedEntityType = ''.obs;
  final RxString selectedFulfillmentMode = ''.obs;
  final RxMap<String, VendorUploadedDoc> uploadedDocs =
      <String, VendorUploadedDoc>{}.obs;
  final RxBool termsAccepted = false.obs;

  final RxBool isLoading = false.obs;
  final RxBool isSavingDraft = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isSendingQuery = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  // Step 1 controllers
  final legalNameCtrl = TextEditingController();
  final storeNameCtrl = TextEditingController();
  final contactPersonCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();

  // Step 2 controllers
  final streetCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final stateCtrl = TextEditingController();
  final pincodeCtrl = TextEditingController();

  // Step 3 controllers (Compliance & Payout Bank)
  final gstinCtrl = TextEditingController();
  final panCtrl = TextEditingController();
  final fssaiCtrl = TextEditingController();
  final accountHolderCtrl = TextEditingController();
  final accountNumberCtrl = TextEditingController();
  final confirmAccountNumberCtrl = TextEditingController();
  final ifscCtrl = TextEditingController();
  final bankNameCtrl = TextEditingController();

  // Query thread controller
  final queryInputCtrl = TextEditingController();

  String _idempotencyKey = '';
  CancelToken? _cancelToken;
  bool _initialized = false;

  @override
  void onInit() {
    super.onInit();
    _idempotencyKey =
        'ojk_vapp_${DateTime.now().microsecondsSinceEpoch}';
    loadOnboardingData();
  }

  @override
  void onClose() {
    _cancelToken?.cancel('disposed');
    legalNameCtrl.dispose();
    storeNameCtrl.dispose();
    contactPersonCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    descriptionCtrl.dispose();
    streetCtrl.dispose();
    cityCtrl.dispose();
    stateCtrl.dispose();
    pincodeCtrl.dispose();
    gstinCtrl.dispose();
    panCtrl.dispose();
    fssaiCtrl.dispose();
    accountHolderCtrl.dispose();
    accountNumberCtrl.dispose();
    confirmAccountNumberCtrl.dispose();
    ifscCtrl.dispose();
    bankNameCtrl.dispose();
    queryInputCtrl.dispose();
    super.onClose();
  }

  Future<void> ensureLoaded() async {
    if (_initialized && config.value != null) return;
    await loadOnboardingData();
  }

  Future<void> loadOnboardingData({bool forceRefresh = false}) async {
    _cancelToken?.cancel('superseded');
    final token = CancelToken();
    _cancelToken = token;

    if (config.value == null) {
      isLoading.value = true;
    }
    hasError.value = false;
    errorMessage.value = '';

    try {
      final results = await Future.wait([
        _repository.fetchConfig(forceRefresh: forceRefresh, cancelToken: token),
        _repository.fetchMyApplication(cancelToken: token),
      ]);
      if (isClosed) return;

      final cfg = results[0] as VendorOnboardingConfig;
      final app = results[1] as VendorApplicationModel;

      config.value = cfg;
      application.value = app;
      _hydrateFieldsFromModel(app, cfg);
      _initialized = true;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel || isClosed) return;
      hasError.value = true;
      errorMessage.value = e.message ?? 'Unable to load vendor onboarding';
    } catch (e) {
      if (isClosed) return;
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  void _hydrateFieldsFromModel(
    VendorApplicationModel app,
    VendorOnboardingConfig cfg,
  ) {
    final user = UserController.orRegister.user.value;

    legalNameCtrl.text = app.legalBusinessName;
    storeNameCtrl.text = app.storeDisplayName;
    contactPersonCtrl.text = app.contactPerson.isNotEmpty
        ? app.contactPerson
        : user.fullName.trim();
    phoneCtrl.text = app.phone.isNotEmpty ? app.phone : user.phoneNumber;
    emailCtrl.text = app.email.isNotEmpty ? app.email : user.email;
    descriptionCtrl.text = app.businessDescription;

    selectedEntityType.value = app.entityType.isNotEmpty
        ? app.entityType
        : (cfg.entityTypes.isNotEmpty ? cfg.entityTypes.first : 'Proprietorship');
    selectedFulfillmentMode.value = app.fulfillmentMode.isNotEmpty
        ? app.fulfillmentMode
        : (cfg.fulfillmentModes.isNotEmpty
            ? cfg.fulfillmentModes.first
            : 'Direct from Shop / Warehouse');

    selectedCategoryIds.assignAll(app.selectedCategoryIds);
    estimatedSkuCount.value = app.estimatedSkuCount;
    streetCtrl.text = app.streetAddress;
    cityCtrl.text = app.city;
    stateCtrl.text = app.state;
    pincodeCtrl.text = app.pincode;

    gstinCtrl.text = app.gstin;
    panCtrl.text = app.pan;
    fssaiCtrl.text = app.fssaiNumber;
    accountHolderCtrl.text = app.accountHolderName;
    ifscCtrl.text = app.ifscCode;
    bankNameCtrl.text = app.bankName;

    uploadedDocs.assignAll(app.documents);
    termsAccepted.value = app.termsAccepted;
  }

  /// Dynamic backend-driven rule: FSSAI licence & FSSAI certificate upload are
  /// required whenever ANY selected category carries `requiresFssai == true`.
  bool get isFssaiRequired {
    final cfg = config.value;
    if (cfg == null) return false;
    final selected = selectedCategoryIds.toSet();
    return cfg.categories.any(
      (c) => selected.contains(c.id) && c.requiresFssai,
    );
  }

  /// Strict RBAC permission check: listing products unlocks ONLY when backend
  /// returns both `status == approved` AND `canListProducts == true`.
  bool get canUnlockVendorHub => application.value.isApprovedSeller;

  void toggleCategory(String categoryId) {
    if (selectedCategoryIds.contains(categoryId)) {
      selectedCategoryIds.remove(categoryId);
    } else {
      selectedCategoryIds.add(categoryId);
    }
  }

  VendorApplicationModel _snapshotDraft() {
    final rawAcc = accountNumberCtrl.text.trim();
    final masked = rawAcc.isNotEmpty
        ? VendorValidators.maskBankAccount(rawAcc)
        : application.value.maskedAccountNumber;
    return application.value.copyWith(
      legalBusinessName: legalNameCtrl.text.trim(),
      storeDisplayName: storeNameCtrl.text.trim(),
      entityType: selectedEntityType.value,
      contactPerson: contactPersonCtrl.text.trim(),
      phone: phoneCtrl.text.trim(),
      email: emailCtrl.text.trim(),
      businessDescription: descriptionCtrl.text.trim(),
      selectedCategoryIds: selectedCategoryIds.toList(growable: false),
      estimatedSkuCount: estimatedSkuCount.value,
      fulfillmentMode: selectedFulfillmentMode.value,
      streetAddress: streetCtrl.text.trim(),
      city: cityCtrl.text.trim(),
      state: stateCtrl.text.trim(),
      pincode: pincodeCtrl.text.trim(),
      gstin: gstinCtrl.text.trim().toUpperCase(),
      pan: panCtrl.text.trim().toUpperCase(),
      fssaiNumber: fssaiCtrl.text.trim(),
      accountHolderName: accountHolderCtrl.text.trim(),
      maskedAccountNumber: masked,
      ifscCode: ifscCtrl.text.trim().toUpperCase(),
      bankName: bankNameCtrl.text.trim(),
      documents: Map<String, VendorUploadedDoc>.from(uploadedDocs),
      termsAccepted: termsAccepted.value,
    );
  }

  String? validateStep(int step) {
    switch (step) {
      case 0:
        if (legalNameCtrl.text.trim().length < 2) {
          return 'Enter your legal business name';
        }
        if (storeNameCtrl.text.trim().length < 2) {
          return 'Enter your store display name';
        }
        if (contactPersonCtrl.text.trim().isEmpty) {
          return 'Enter primary contact name';
        }
        if (phoneCtrl.text.trim().length < 10) {
          return 'Enter a valid mobile number';
        }
        if (!emailCtrl.text.trim().contains('@')) {
          return 'Enter a valid business email';
        }
        return null;
      case 1:
        if (selectedCategoryIds.isEmpty) {
          return 'Select at least 1 selling category';
        }
        if (streetCtrl.text.trim().isEmpty || cityCtrl.text.trim().isEmpty) {
          return 'Enter your store street address and city';
        }
        return VendorValidators.validatePincode(pincodeCtrl.text);
      case 2:
        final gstErr = VendorValidators.validateGstin(gstinCtrl.text);
        if (gstErr != null) return gstErr;
        final panErr = VendorValidators.validatePan(panCtrl.text);
        if (panErr != null) return panErr;
        final fssaiErr = VendorValidators.validateFssai(
          fssaiCtrl.text,
          isMandatory: isFssaiRequired,
        );
        if (fssaiErr != null) return fssaiErr;
        if (accountHolderCtrl.text.trim().isEmpty) {
          return 'Enter bank account holder name';
        }
        final acc = accountNumberCtrl.text.trim();
        final confirm = confirmAccountNumberCtrl.text.trim();
        if (acc.isEmpty && application.value.maskedAccountNumber.isEmpty) {
          return 'Enter bank account number';
        }
        if (acc.isNotEmpty && (acc.length < 8 || acc != confirm)) {
          return 'Bank account numbers must match (min 8 digits)';
        }
        final ifscErr = VendorValidators.validateIfsc(ifscCtrl.text);
        if (ifscErr != null) return ifscErr;
        if (bankNameCtrl.text.trim().isEmpty) {
          return 'Enter bank name';
        }
        return null;
      case 3:
        final rules = config.value?.documentRules ?? const [];
        final food = isFssaiRequired;
        for (final rule in rules) {
          if (rule.isMandatory(foodSelected: food)) {
            final doc = uploadedDocs[rule.docType];
            if (doc == null ||
                doc.uploadState != VendorDocUploadState.uploaded) {
              return 'Please upload ${rule.title}';
            }
          }
        }
        return null;
      case 4:
        if (!termsAccepted.value) {
          return 'Accept the Vendor Partnership Terms to submit';
        }
        return null;
      default:
        return null;
    }
  }

  Future<bool> saveDraftAndNext() async {
    final err = validateStep(currentStep.value);
    if (err != null) {
      TLoaders.warningSnackBar(title: 'Check Step', message: err);
      return false;
    }
    await saveDraft();
    if (currentStep.value < 4) {
      currentStep.value = currentStep.value + 1;
    }
    return true;
  }

  void goToStep(int step) {
    currentStep.value = step.clamp(0, 4);
  }

  Future<void> saveDraft() async {
    isSavingDraft.value = true;
    try {
      final snapshot = _snapshotDraft();
      final saved = await _repository.saveDraft(
        snapshot,
        rawAccountNumber: accountNumberCtrl.text.trim(),
      );
      application.value = saved;
    } finally {
      isSavingDraft.value = false;
    }
  }

  /// Validates mime/extension & file size (`<= maxSizeMb`), uploads document
  /// with progress tracking, and supports instant retry on failure.
  Future<void> attachAndUploadDocument({
    required VendorDocumentRule rule,
    required String fileName,
    required int fileSizeBytes,
    String localPath = '',
    bool simulateFailure = false,
  }) async {
    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';
    if (!rule.allowedExtensions.contains(ext)) {
      uploadedDocs[rule.docType] = VendorUploadedDoc(
        docType: rule.docType,
        fileName: fileName,
        fileSizeBytes: fileSizeBytes,
        uploadState: VendorDocUploadState.failed,
        progress: 0,
        errorMessage: 'Allowed formats: ${rule.allowedExtensions.join(', ').toUpperCase()}',
      );
      return;
    }

    final maxBytes = rule.maxSizeMb * 1024 * 1024;
    if (fileSizeBytes > maxBytes) {
      uploadedDocs[rule.docType] = VendorUploadedDoc(
        docType: rule.docType,
        fileName: fileName,
        fileSizeBytes: fileSizeBytes,
        uploadState: VendorDocUploadState.failed,
        progress: 0,
        errorMessage: 'File exceeds ${rule.maxSizeMb} MB limit',
      );
      return;
    }

    final mime = ext == 'pdf' ? 'application/pdf' : 'image/$ext';
    final initialDoc = VendorUploadedDoc(
      docType: rule.docType,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      mimeType: mime,
      localPath: localPath,
      uploadState: VendorDocUploadState.uploading,
      progress: 0.15,
    );
    uploadedDocs[rule.docType] = initialDoc;

    if (simulateFailure) {
      uploadedDocs[rule.docType] = initialDoc.copyWith(
        uploadState: VendorDocUploadState.failed,
        progress: 0.0,
        errorMessage: 'Upload interrupted. Tap retry.',
      );
      return;
    }

    try {
      final appId = application.value.applicationId.isNotEmpty
          ? application.value.applicationId
          : 'draft_local';
      final uploaded = await _repository.uploadDocument(
        applicationId: appId,
        doc: initialDoc,
        onProgress: (p) {
          final current = uploadedDocs[rule.docType];
          if (current != null &&
              current.uploadState == VendorDocUploadState.uploading) {
            uploadedDocs[rule.docType] = current.copyWith(progress: p);
          }
        },
      );
      uploadedDocs[rule.docType] = uploaded;
    } catch (e) {
      uploadedDocs[rule.docType] = initialDoc.copyWith(
        uploadState: VendorDocUploadState.failed,
        progress: 0.0,
        errorMessage: e.toString(),
      );
    }
  }

  void removeDocument(String docType) {
    uploadedDocs.remove(docType);
  }

  Future<bool> submitFinalApplication() async {
    for (var s = 0; s <= 4; s++) {
      final err = validateStep(s);
      if (err != null) {
        currentStep.value = s;
        TLoaders.warningSnackBar(title: 'Complete Step ${s + 1}', message: err);
        return false;
      }
    }

    isSubmitting.value = true;
    try {
      final snapshot = _snapshotDraft();
      final result = snapshot.status == VendorApplicationStatus.actionRequired
          ? await _repository.resubmitApplication(
              snapshot,
              rawAccountNumber: accountNumberCtrl.text.trim(),
            )
          : await _repository.submitApplication(
              snapshot,
              idempotencyKey: _idempotencyKey,
              rawAccountNumber: accountNumberCtrl.text.trim(),
            );
      application.value = result;
      return true;
    } catch (e) {
      TLoaders.errorSnackBar(title: 'Submission Failed', message: e.toString());
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> sendQueryMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || application.value.applicationId.isEmpty) return;
    isSendingQuery.value = true;
    try {
      final msg = await _repository.sendQueryMessage(
        applicationId: application.value.applicationId,
        message: trimmed,
      );
      application.value = application.value.copyWith(
        queries: [...application.value.queries, msg],
      );
      queryInputCtrl.clear();
    } finally {
      isSendingQuery.value = false;
    }
  }

  Future<VendorInquiryModel> submitGeneralInquiry({
    required String name,
    required String phone,
    required String businessType,
    required String city,
    required String message,
  }) async {
    final created = await _repository.submitGeneralInquiry(
      name: name,
      phone: phone,
      businessType: businessType,
      city: city,
      message: message,
    );
    lastInquiry.value = created;
    return created;
  }

  /// Debug-only status switcher (`kDebugMode`) to test every Super Admin stage.
  Future<void> debugSwitchStatus(
    VendorApplicationStatus nextStatus, {
    String note = '',
  }) async {
    if (!kDebugMode) return;
    final next = await _repository.debugSwitchStatus(nextStatus, note: note);
    application.value = next;
  }
}
