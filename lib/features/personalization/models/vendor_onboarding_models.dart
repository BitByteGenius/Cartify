enum VendorApplicationStatus {
  none,
  draft,
  submitted,
  underReview,
  actionRequired,
  approved,
  rejected,
  suspended;

  static VendorApplicationStatus parse(dynamic raw) {
    switch ('${raw ?? ''}'.toLowerCase().trim()) {
      case 'draft':
        return VendorApplicationStatus.draft;
      case 'submitted':
        return VendorApplicationStatus.submitted;
      case 'under_review':
      case 'underreview':
        return VendorApplicationStatus.underReview;
      case 'action_required':
      case 'actionrequired':
        return VendorApplicationStatus.actionRequired;
      case 'approved':
        return VendorApplicationStatus.approved;
      case 'rejected':
        return VendorApplicationStatus.rejected;
      case 'suspended':
        return VendorApplicationStatus.suspended;
      default:
        return VendorApplicationStatus.none;
    }
  }

  String toApiValue() {
    switch (this) {
      case VendorApplicationStatus.draft:
        return 'draft';
      case VendorApplicationStatus.submitted:
        return 'submitted';
      case VendorApplicationStatus.underReview:
        return 'under_review';
      case VendorApplicationStatus.actionRequired:
        return 'action_required';
      case VendorApplicationStatus.approved:
        return 'approved';
      case VendorApplicationStatus.rejected:
        return 'rejected';
      case VendorApplicationStatus.suspended:
        return 'suspended';
      case VendorApplicationStatus.none:
        return 'none';
    }
  }

  String get displayLabel {
    switch (this) {
      case VendorApplicationStatus.draft:
        return 'Draft Saved';
      case VendorApplicationStatus.submitted:
        return 'Submitted';
      case VendorApplicationStatus.underReview:
        return 'Under Super Admin Review';
      case VendorApplicationStatus.actionRequired:
        return 'Action Required';
      case VendorApplicationStatus.approved:
        return 'Approved Partner';
      case VendorApplicationStatus.rejected:
        return 'Rejected';
      case VendorApplicationStatus.suspended:
        return 'Suspended';
      case VendorApplicationStatus.none:
        return 'Not Applied';
    }
  }

  bool get hasSubmittedApplication =>
      this == VendorApplicationStatus.submitted ||
      this == VendorApplicationStatus.underReview ||
      this == VendorApplicationStatus.actionRequired ||
      this == VendorApplicationStatus.approved ||
      this == VendorApplicationStatus.rejected ||
      this == VendorApplicationStatus.suspended;
}

/// Client-side format validators for Indian business/KYC fields.
class VendorValidators {
  VendorValidators._();

  static final RegExp _gstRegex = RegExp(
    r'^(0[1-9]|[1-2][0-9]|3[0-8])[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$',
  );
  static final RegExp _panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
  static final RegExp _fssaiRegex = RegExp(r'^[12][0-9]{13}$');
  static final RegExp _ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
  static final RegExp _pinRegex = RegExp(r'^[1-9][0-9]{5}$');

  static String? validateGstin(String? raw) {
    final v = (raw ?? '').trim().toUpperCase();
    if (v.isEmpty) return 'GSTIN is required';
    if (v.length != 15 || !_gstRegex.hasMatch(v)) {
      return 'Enter a valid 15-character GSTIN (e.g., 27AABCU9603R1ZM)';
    }
    return null;
  }

  static String? validatePan(String? raw) {
    final v = (raw ?? '').trim().toUpperCase();
    if (v.isEmpty) return 'PAN is required';
    if (!_panRegex.hasMatch(v)) {
      return 'Enter a valid 10-character PAN (e.g., ABCDE1234F)';
    }
    return null;
  }

  static String? validateFssai(String? raw, {required bool isMandatory}) {
    final v = (raw ?? '').trim();
    if (v.isEmpty) {
      return isMandatory
          ? '14-digit FSSAI number is mandatory for food & beverage categories'
          : null;
    }
    if (!_fssaiRegex.hasMatch(v)) {
      return 'Enter a valid 14-digit FSSAI licence starting with 1 or 2';
    }
    return null;
  }

  static String? validateIfsc(String? raw) {
    final v = (raw ?? '').trim().toUpperCase();
    if (v.isEmpty) return 'IFSC code is required';
    if (!_ifscRegex.hasMatch(v)) {
      return 'Enter a valid 11-character IFSC (e.g., HDFC0001234)';
    }
    return null;
  }

  static String? validatePincode(String? raw) {
    final v = (raw ?? '').trim();
    if (v.isEmpty) return 'Pincode is required';
    if (!_pinRegex.hasMatch(v)) {
      return 'Enter a valid 6-digit Indian pincode';
    }
    return null;
  }

  static String maskBankAccount(String accountNumber) {
    final clean = accountNumber.replaceAll(RegExp(r'\s+'), '');
    if (clean.isEmpty) return '';
    if (clean.length <= 4) return '•••• $clean';
    return '•••• ${clean.substring(clean.length - 4)}';
  }
}

class VendorCategoryRule {
  const VendorCategoryRule({
    required this.id,
    required this.label,
    required this.requiresFssai,
    this.iconKey = 'eco',
  });

  final String id;
  final String label;
  final bool requiresFssai;
  final String iconKey;

  factory VendorCategoryRule.fromJson(Map<String, dynamic> json) =>
      VendorCategoryRule(
        id: '${json['id'] ?? ''}',
        label: '${json['label'] ?? ''}',
        requiresFssai: json['requiresFssai'] == true,
        iconKey: '${json['iconKey'] ?? 'eco'}',
      );
}

class VendorDocumentRule {
  const VendorDocumentRule({
    required this.docType,
    required this.title,
    required this.subtitle,
    required this.required,
    this.requiredOnlyForFood = false,
    this.maxSizeMb = 5,
    this.allowedExtensions = const ['pdf', 'jpg', 'jpeg', 'png'],
  });

  final String docType;
  final String title;
  final String subtitle;
  final bool required;
  final bool requiredOnlyForFood;
  final int maxSizeMb;
  final List<String> allowedExtensions;

  bool isMandatory({required bool foodSelected}) =>
      required || (requiredOnlyForFood && foodSelected);

  factory VendorDocumentRule.fromJson(Map<String, dynamic> json) =>
      VendorDocumentRule(
        docType: '${json['docType'] ?? ''}',
        title: '${json['title'] ?? ''}',
        subtitle: '${json['subtitle'] ?? ''}',
        required: json['required'] == true,
        requiredOnlyForFood: json['requiredOnlyForFood'] == true,
        maxSizeMb: int.tryParse('${json['maxSizeMb'] ?? 5}') ?? 5,
        allowedExtensions:
            (json['allowedExtensions'] as List<dynamic>? ??
                    const ['pdf', 'jpg', 'jpeg', 'png'])
                .map((e) => e.toString().toLowerCase())
                .toList(growable: false),
      );
}

class VendorRoadmapStep {
  const VendorRoadmapStep({
    required this.step,
    required this.title,
    required this.subtitle,
  });

  final int step;
  final String title;
  final String subtitle;

  factory VendorRoadmapStep.fromJson(Map<String, dynamic> json) =>
      VendorRoadmapStep(
        step: int.tryParse('${json['step'] ?? 1}') ?? 1,
        title: '${json['title'] ?? ''}',
        subtitle: '${json['subtitle'] ?? ''}',
      );
}

class VendorOnboardingConfig {
  const VendorOnboardingConfig({
    required this.categories,
    required this.entityTypes,
    required this.fulfillmentModes,
    required this.documentRules,
    required this.benefits,
    required this.roadmapSteps,
    this.slaSummary = 'Super Admin verification typically completes in 24–48 hrs.',
    this.termsTitle = 'OjiKart Vendor Partnership Terms',
    this.termsBody =
        'I declare that all submitted business, GSTIN, PAN, FSSAI, and bank payout details belong to the authorized legal entity.',
    this.heroTitle = 'Sell on OjiKart',
    this.heroSubtitle =
        'Reach thousands of local hyperlocal shoppers in 10–15 minutes.',
  });

  final List<VendorCategoryRule> categories;
  final List<String> entityTypes;
  final List<String> fulfillmentModes;
  final List<VendorDocumentRule> documentRules;
  final List<String> benefits;
  final List<VendorRoadmapStep> roadmapSteps;
  final String slaSummary;
  final String termsTitle;
  final String termsBody;
  final String heroTitle;
  final String heroSubtitle;

  factory VendorOnboardingConfig.fromJson(Map<String, dynamic> json) =>
      VendorOnboardingConfig(
        categories: (json['categories'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((e) => VendorCategoryRule.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false),
        entityTypes: (json['entityTypes'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(growable: false),
        fulfillmentModes:
            (json['fulfillmentModes'] as List<dynamic>? ?? const [])
                .map((e) => e.toString())
                .toList(growable: false),
        documentRules: (json['documentRules'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((e) => VendorDocumentRule.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false),
        benefits: (json['benefits'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(growable: false),
        roadmapSteps: (json['roadmapSteps'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((e) => VendorRoadmapStep.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false),
        slaSummary:
            '${json['slaSummary'] ?? 'Super Admin verification typically completes in 24–48 hrs.'}',
        termsTitle: '${json['termsTitle'] ?? 'OjiKart Vendor Partnership Terms'}',
        termsBody:
            '${json['termsBody'] ?? 'I declare all submitted business, tax & bank details are accurate.'}',
        heroTitle: '${json['heroTitle'] ?? 'Sell on OjiKart'}',
        heroSubtitle:
            '${json['heroSubtitle'] ?? 'Reach thousands of local hyperlocal shoppers in 10–15 minutes.'}',
      );
}

enum VendorDocUploadState { idle, uploading, uploaded, failed }

class VendorUploadedDoc {
  const VendorUploadedDoc({
    required this.docType,
    required this.fileName,
    this.fileSizeBytes = 0,
    this.mimeType = 'application/pdf',
    this.remoteUrl = '',
    this.localPath = '',
    this.uploadState = VendorDocUploadState.uploaded,
    this.progress = 1.0,
    this.errorMessage = '',
  });

  final String docType;
  final String fileName;
  final int fileSizeBytes;
  final String mimeType;
  final String remoteUrl;
  final String localPath;
  final VendorDocUploadState uploadState;
  final double progress;
  final String errorMessage;

  String get formattedSize {
    if (fileSizeBytes <= 0) return 'Ready';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).round()} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  VendorUploadedDoc copyWith({
    String? fileName,
    int? fileSizeBytes,
    String? mimeType,
    String? remoteUrl,
    String? localPath,
    VendorDocUploadState? uploadState,
    double? progress,
    String? errorMessage,
  }) {
    return VendorUploadedDoc(
      docType: docType,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      mimeType: mimeType ?? this.mimeType,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      localPath: localPath ?? this.localPath,
      uploadState: uploadState ?? this.uploadState,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  factory VendorUploadedDoc.fromJson(Map<String, dynamic> json) =>
      VendorUploadedDoc(
        docType: '${json['docType'] ?? ''}',
        fileName: '${json['fileName'] ?? ''}',
        fileSizeBytes: int.tryParse('${json['fileSizeBytes'] ?? 0}') ?? 0,
        mimeType: '${json['mimeType'] ?? 'image/jpeg'}',
        remoteUrl: '${json['remoteUrl'] ?? ''}',
        localPath: '${json['localPath'] ?? ''}',
        uploadState: json['uploadState'] == 'failed'
            ? VendorDocUploadState.failed
            : VendorDocUploadState.uploaded,
      );

  Map<String, dynamic> toJson() => {
        'docType': docType,
        'fileName': fileName,
        'fileSizeBytes': fileSizeBytes,
        'mimeType': mimeType,
        'remoteUrl': remoteUrl,
      };
}

class VendorTimelineEvent {
  const VendorTimelineEvent({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.completed,
    this.timestampLabel = '',
  });

  final String key;
  final String title;
  final String subtitle;
  final bool completed;
  final String timestampLabel;

  factory VendorTimelineEvent.fromJson(Map<String, dynamic> json) =>
      VendorTimelineEvent(
        key: '${json['key'] ?? ''}',
        title: '${json['title'] ?? ''}',
        subtitle: '${json['subtitle'] ?? ''}',
        completed: json['completed'] == true,
        timestampLabel: '${json['timestampLabel'] ?? ''}',
      );
}

class VendorQueryMessage {
  const VendorQueryMessage({
    required this.id,
    required this.senderRole,
    required this.senderName,
    required this.message,
    this.attachmentName = '',
    this.createdAtLabel = 'Just now',
    this.isRead = true,
  });

  final String id;
  final String senderRole;
  final String senderName;
  final String message;
  final String attachmentName;
  final String createdAtLabel;
  final bool isRead;

  bool get isFromSuperAdmin => senderRole == 'super_admin';

  factory VendorQueryMessage.fromJson(Map<String, dynamic> json) =>
      VendorQueryMessage(
        id: '${json['id'] ?? ''}',
        senderRole: '${json['senderRole'] ?? 'applicant'}',
        senderName: '${json['senderName'] ?? 'Applicant'}',
        message: '${json['message'] ?? ''}',
        attachmentName: '${json['attachmentName'] ?? ''}',
        createdAtLabel: '${json['createdAtLabel'] ?? ''}',
        isRead: json['isRead'] != false,
      );
}

class VendorRequiredFixItem {
  const VendorRequiredFixItem({
    required this.fieldKey,
    required this.stepIndex,
    required this.title,
    required this.reason,
  });

  final String fieldKey;
  final int stepIndex;
  final String title;
  final String reason;

  factory VendorRequiredFixItem.fromJson(Map<String, dynamic> json) =>
      VendorRequiredFixItem(
        fieldKey: '${json['fieldKey'] ?? ''}',
        stepIndex: int.tryParse('${json['stepIndex'] ?? 3}') ?? 3,
        title: '${json['title'] ?? ''}',
        reason: '${json['reason'] ?? ''}',
      );
}

class VendorApplicationModel {
  const VendorApplicationModel({
    this.applicationId = '',
    this.referenceCode = '',
    this.status = VendorApplicationStatus.none,
    this.canListProducts = false,
    this.legalBusinessName = '',
    this.storeDisplayName = '',
    this.entityType = '',
    this.contactPerson = '',
    this.phone = '',
    this.email = '',
    this.businessDescription = '',
    this.selectedCategoryIds = const [],
    this.estimatedSkuCount = 25,
    this.fulfillmentMode = '',
    this.streetAddress = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.gstin = '',
    this.pan = '',
    this.fssaiNumber = '',
    this.accountHolderName = '',
    this.maskedAccountNumber = '',
    this.ifscCode = '',
    this.bankName = '',
    this.documents = const {},
    this.timeline = const [],
    this.queries = const [],
    this.requiredFixes = const [],
    this.reviewerNote = '',
    this.reapplyAfterDate = '',
    this.submittedAtLabel = '',
    this.termsAccepted = false,
  });

  final String applicationId;
  final String referenceCode;
  final VendorApplicationStatus status;

  /// Strict server-controlled RBAC permission; product listing ONLY unlocks
  /// when `status == VendorApplicationStatus.approved && canListProducts == true`.
  final bool canListProducts;

  final String legalBusinessName;
  final String storeDisplayName;
  final String entityType;
  final String contactPerson;
  final String phone;
  final String email;
  final String businessDescription;

  final List<String> selectedCategoryIds;
  final int estimatedSkuCount;
  final String fulfillmentMode;
  final String streetAddress;
  final String city;
  final String state;
  final String pincode;

  final String gstin;
  final String pan;
  final String fssaiNumber;
  final String accountHolderName;
  final String maskedAccountNumber;
  final String ifscCode;
  final String bankName;

  final Map<String, VendorUploadedDoc> documents;
  final List<VendorTimelineEvent> timeline;
  final List<VendorQueryMessage> queries;
  final List<VendorRequiredFixItem> requiredFixes;
  final String reviewerNote;
  final String reapplyAfterDate;
  final String submittedAtLabel;
  final bool termsAccepted;

  bool get isApprovedSeller =>
      status == VendorApplicationStatus.approved && canListProducts;

  int get unreadSuperAdminCount =>
      queries.where((q) => q.isFromSuperAdmin && !q.isRead).length;

  VendorApplicationModel copyWith({
    String? applicationId,
    String? referenceCode,
    VendorApplicationStatus? status,
    bool? canListProducts,
    String? legalBusinessName,
    String? storeDisplayName,
    String? entityType,
    String? contactPerson,
    String? phone,
    String? email,
    String? businessDescription,
    List<String>? selectedCategoryIds,
    int? estimatedSkuCount,
    String? fulfillmentMode,
    String? streetAddress,
    String? city,
    String? state,
    String? pincode,
    String? gstin,
    String? pan,
    String? fssaiNumber,
    String? accountHolderName,
    String? maskedAccountNumber,
    String? ifscCode,
    String? bankName,
    Map<String, VendorUploadedDoc>? documents,
    List<VendorTimelineEvent>? timeline,
    List<VendorQueryMessage>? queries,
    List<VendorRequiredFixItem>? requiredFixes,
    String? reviewerNote,
    String? reapplyAfterDate,
    String? submittedAtLabel,
    bool? termsAccepted,
  }) {
    return VendorApplicationModel(
      applicationId: applicationId ?? this.applicationId,
      referenceCode: referenceCode ?? this.referenceCode,
      status: status ?? this.status,
      canListProducts: canListProducts ?? this.canListProducts,
      legalBusinessName: legalBusinessName ?? this.legalBusinessName,
      storeDisplayName: storeDisplayName ?? this.storeDisplayName,
      entityType: entityType ?? this.entityType,
      contactPerson: contactPerson ?? this.contactPerson,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      businessDescription: businessDescription ?? this.businessDescription,
      selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
      estimatedSkuCount: estimatedSkuCount ?? this.estimatedSkuCount,
      fulfillmentMode: fulfillmentMode ?? this.fulfillmentMode,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      gstin: gstin ?? this.gstin,
      pan: pan ?? this.pan,
      fssaiNumber: fssaiNumber ?? this.fssaiNumber,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      maskedAccountNumber: maskedAccountNumber ?? this.maskedAccountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      bankName: bankName ?? this.bankName,
      documents: documents ?? this.documents,
      timeline: timeline ?? this.timeline,
      queries: queries ?? this.queries,
      requiredFixes: requiredFixes ?? this.requiredFixes,
      reviewerNote: reviewerNote ?? this.reviewerNote,
      reapplyAfterDate: reapplyAfterDate ?? this.reapplyAfterDate,
      submittedAtLabel: submittedAtLabel ?? this.submittedAtLabel,
      termsAccepted: termsAccepted ?? this.termsAccepted,
    );
  }

  factory VendorApplicationModel.fromJson(Map<String, dynamic> json) {
    final docsRaw = json['documents'];
    final docsMap = <String, VendorUploadedDoc>{};
    if (docsRaw is Map) {
      docsRaw.forEach((k, v) {
        if (v is Map) {
          docsMap[k.toString()] =
              VendorUploadedDoc.fromJson(Map<String, dynamic>.from(v));
        }
      });
    } else if (docsRaw is List) {
      for (final v in docsRaw) {
        if (v is Map) {
          final d = VendorUploadedDoc.fromJson(Map<String, dynamic>.from(v));
          if (d.docType.isNotEmpty) docsMap[d.docType] = d;
        }
      }
    }

    return VendorApplicationModel(
      applicationId: '${json['applicationId'] ?? json['id'] ?? ''}',
      referenceCode: '${json['referenceCode'] ?? ''}',
      status: VendorApplicationStatus.parse(json['status']),
      canListProducts: json['canListProducts'] == true,
      legalBusinessName: '${json['legalBusinessName'] ?? ''}',
      storeDisplayName: '${json['storeDisplayName'] ?? ''}',
      entityType: '${json['entityType'] ?? ''}',
      contactPerson: '${json['contactPerson'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      email: '${json['email'] ?? ''}',
      businessDescription: '${json['businessDescription'] ?? ''}',
      selectedCategoryIds:
          (json['selectedCategoryIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(growable: false),
      estimatedSkuCount:
          int.tryParse('${json['estimatedSkuCount'] ?? 25}') ?? 25,
      fulfillmentMode: '${json['fulfillmentMode'] ?? ''}',
      streetAddress: '${json['streetAddress'] ?? ''}',
      city: '${json['city'] ?? ''}',
      state: '${json['state'] ?? ''}',
      pincode: '${json['pincode'] ?? ''}',
      gstin: '${json['gstin'] ?? ''}',
      pan: '${json['pan'] ?? ''}',
      fssaiNumber: '${json['fssaiNumber'] ?? ''}',
      accountHolderName: '${json['accountHolderName'] ?? ''}',
      maskedAccountNumber: '${json['maskedAccountNumber'] ?? ''}',
      ifscCode: '${json['ifscCode'] ?? ''}',
      bankName: '${json['bankName'] ?? ''}',
      documents: docsMap,
      timeline: (json['timeline'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => VendorTimelineEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      queries: (json['queries'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => VendorQueryMessage.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      requiredFixes: (json['requiredFixes'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (e) => VendorRequiredFixItem.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(growable: false),
      reviewerNote: '${json['reviewerNote'] ?? ''}',
      reapplyAfterDate: '${json['reapplyAfterDate'] ?? ''}',
      submittedAtLabel: '${json['submittedAtLabel'] ?? ''}',
      termsAccepted: json['termsAccepted'] == true,
    );
  }

  Map<String, dynamic> toPayloadJson({String? rawAccountNumber}) => {
        if (applicationId.isNotEmpty) 'applicationId': applicationId,
        'legalBusinessName': legalBusinessName,
        'storeDisplayName': storeDisplayName,
        'entityType': entityType,
        'contactPerson': contactPerson,
        'phone': phone,
        'email': email,
        'businessDescription': businessDescription,
        'selectedCategoryIds': selectedCategoryIds,
        'estimatedSkuCount': estimatedSkuCount,
        'fulfillmentMode': fulfillmentMode,
        'streetAddress': streetAddress,
        'city': city,
        'state': state,
        'pincode': pincode,
        'gstin': gstin.trim().toUpperCase(),
        'pan': pan.trim().toUpperCase(),
        'fssaiNumber': fssaiNumber.trim(),
        'accountHolderName': accountHolderName,
        if (rawAccountNumber != null && rawAccountNumber.isNotEmpty)
          'accountNumber': rawAccountNumber,
        'maskedAccountNumber': maskedAccountNumber,
        'ifscCode': ifscCode.trim().toUpperCase(),
        'bankName': bankName,
        'documents': documents.values.map((d) => d.toJson()).toList(),
        'termsAccepted': termsAccepted,
      };
}

class VendorInquiryModel {
  const VendorInquiryModel({
    required this.ticketId,
    required this.name,
    required this.phone,
    required this.businessType,
    required this.city,
    required this.message,
    this.createdAtLabel = 'Just now',
    this.status = 'Assigned to Super Admin',
  });

  final String ticketId;
  final String name;
  final String phone;
  final String businessType;
  final String city;
  final String message;
  final String createdAtLabel;
  final String status;

  factory VendorInquiryModel.fromJson(Map<String, dynamic> json) =>
      VendorInquiryModel(
        ticketId: '${json['ticketId'] ?? '#VQ-2091'}',
        name: '${json['name'] ?? ''}',
        phone: '${json['phone'] ?? ''}',
        businessType: '${json['businessType'] ?? ''}',
        city: '${json['city'] ?? ''}',
        message: '${json['message'] ?? ''}',
        createdAtLabel: '${json['createdAtLabel'] ?? 'Just now'}',
        status: '${json['status'] ?? 'Assigned to Super Admin'}',
      );
}
