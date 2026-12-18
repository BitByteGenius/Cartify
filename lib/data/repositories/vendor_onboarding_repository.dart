import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/dio_client.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_account_and_vendor_payload.dart';
import 'package:cartify/features/personalization/models/vendor_onboarding_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Abstract API-driven repository for "Sell on OjiKart" Vendor Onboarding,
/// Super Admin verification pipeline, query threads, and RBAC permission sync.
abstract class VendorOnboardingRepository {
  Future<VendorOnboardingConfig> fetchConfig({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<VendorApplicationModel> fetchMyApplication({CancelToken? cancelToken});

  Future<VendorApplicationModel> saveDraft(
    VendorApplicationModel draft, {
    String? rawAccountNumber,
    CancelToken? cancelToken,
  });

  Future<VendorApplicationModel> submitApplication(
    VendorApplicationModel application, {
    required String idempotencyKey,
    String? rawAccountNumber,
    CancelToken? cancelToken,
  });

  Future<VendorUploadedDoc> uploadDocument({
    required String applicationId,
    required VendorUploadedDoc doc,
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  });

  Future<List<VendorQueryMessage>> fetchQueries(
    String applicationId, {
    CancelToken? cancelToken,
  });

  Future<VendorQueryMessage> sendQueryMessage({
    required String applicationId,
    required String message,
    String attachmentName = '',
    CancelToken? cancelToken,
  });

  Future<VendorApplicationModel> resubmitApplication(
    VendorApplicationModel updated, {
    String? rawAccountNumber,
    CancelToken? cancelToken,
  });

  Future<VendorInquiryModel> submitGeneralInquiry({
    required String name,
    required String phone,
    required String businessType,
    required String city,
    required String message,
    CancelToken? cancelToken,
  });

  /// Debug/QA-only hook used in `kDebugMode` & automated tests to simulate
  /// Super Admin transitions (`under_review`, `action_required`, `approved`,
  /// `rejected`). No-op on remote production repositories.
  Future<VendorApplicationModel> debugSwitchStatus(
    VendorApplicationStatus nextStatus, {
    String note = '',
  });
}

class VendorOnboardingRepositoryProvider {
  VendorOnboardingRepositoryProvider._();

  static VendorOnboardingRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockVendorOnboardingRepository();
    }
    return RemoteVendorOnboardingRepository(apiClient ?? ApiClient.instance);
  }
}

class MockVendorOnboardingRepository implements VendorOnboardingRepository {
  VendorApplicationModel _app = const VendorApplicationModel();
  final Set<String> _submittedKeys = <String>{};
  int _seq = 1042;

  @override
  Future<VendorOnboardingConfig> fetchConfig({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    return VendorOnboardingConfig.fromJson(mockVendorOnboardingConfigJson);
  }

  @override
  Future<VendorApplicationModel> fetchMyApplication({
    CancelToken? cancelToken,
  }) async =>
      _app;

  @override
  Future<VendorApplicationModel> saveDraft(
    VendorApplicationModel draft, {
    String? rawAccountNumber,
    CancelToken? cancelToken,
  }) async {
    final nextId = draft.applicationId.isNotEmpty
        ? draft.applicationId
        : 'vapp_${++_seq}';
    final masked = rawAccountNumber != null && rawAccountNumber.isNotEmpty
        ? VendorValidators.maskBankAccount(rawAccountNumber)
        : draft.maskedAccountNumber;
    _app = draft.copyWith(
      applicationId: nextId,
      status: _app.status.hasSubmittedApplication
          ? _app.status
          : VendorApplicationStatus.draft,
      maskedAccountNumber: masked,
    );
    return _app;
  }

  @override
  Future<VendorApplicationModel> submitApplication(
    VendorApplicationModel application, {
    required String idempotencyKey,
    String? rawAccountNumber,
    CancelToken? cancelToken,
  }) async {
    if (_submittedKeys.contains(idempotencyKey) &&
        _app.status.hasSubmittedApplication) {
      return _app;
    }
    _submittedKeys.add(idempotencyKey);

    final id = application.applicationId.isNotEmpty
        ? application.applicationId
        : 'vapp_${++_seq}';
    final ref = application.referenceCode.isNotEmpty
        ? application.referenceCode
        : '#OJ-$_seq';
    final masked = rawAccountNumber != null && rawAccountNumber.isNotEmpty
        ? VendorValidators.maskBankAccount(rawAccountNumber)
        : application.maskedAccountNumber;

    _app = application.copyWith(
      applicationId: id,
      referenceCode: ref,
      status: VendorApplicationStatus.submitted,
      canListProducts: false,
      maskedAccountNumber: masked,
      submittedAtLabel: 'Just now',
      timeline: [
        const VendorTimelineEvent(
          key: 'submitted',
          title: 'Application Submitted',
          subtitle: 'Received by OjiKart Super Admin compliance queue',
          completed: true,
          timestampLabel: 'Just now',
        ),
        const VendorTimelineEvent(
          key: 'under_review',
          title: 'Super Admin Verification',
          subtitle: 'KYC, GSTIN, FSSAI & Bank verification (24–48 hrs)',
          completed: false,
        ),
        const VendorTimelineEvent(
          key: 'decision',
          title: 'Final Approval & Vendor Hub Unlock',
          subtitle: 'RBAC seller listing enabled upon approval',
          completed: false,
        ),
      ],
      queries: [
        VendorQueryMessage(
          id: 'vq_welcome',
          senderRole: 'super_admin',
          senderName: 'OjiKart Super Admin Desk',
          message:
              'Application $ref received! Feel free to ask any onboarding questions in this thread.',
          createdAtLabel: 'Just now',
          isRead: true,
        ),
      ],
    );
    return _app;
  }

  @override
  Future<VendorUploadedDoc> uploadDocument({
    required String applicationId,
    required VendorUploadedDoc doc,
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  }) async {
    onProgress?.call(0.45);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    onProgress?.call(1.0);
    return doc.copyWith(
      uploadState: VendorDocUploadState.uploaded,
      progress: 1.0,
      remoteUrl: 'https://cdn.ojikart.app/vendor-docs/$applicationId/${doc.docType}',
      errorMessage: '',
    );
  }

  @override
  Future<List<VendorQueryMessage>> fetchQueries(
    String applicationId, {
    CancelToken? cancelToken,
  }) async =>
      _app.queries;

  @override
  Future<VendorQueryMessage> sendQueryMessage({
    required String applicationId,
    required String message,
    String attachmentName = '',
    CancelToken? cancelToken,
  }) async {
    final msg = VendorQueryMessage(
      id: 'vq_${DateTime.now().microsecondsSinceEpoch}',
      senderRole: 'applicant',
      senderName:
          _app.contactPerson.isNotEmpty ? _app.contactPerson : 'Applicant',
      message: message.trim(),
      attachmentName: attachmentName,
      createdAtLabel: 'Just now',
    );
    _app = _app.copyWith(queries: [..._app.queries, msg]);
    return msg;
  }

  @override
  Future<VendorApplicationModel> resubmitApplication(
    VendorApplicationModel updated, {
    String? rawAccountNumber,
    CancelToken? cancelToken,
  }) async {
    final masked = rawAccountNumber != null && rawAccountNumber.isNotEmpty
        ? VendorValidators.maskBankAccount(rawAccountNumber)
        : updated.maskedAccountNumber;
    _app = updated.copyWith(
      status: VendorApplicationStatus.underReview,
      canListProducts: false,
      maskedAccountNumber: masked,
      requiredFixes: const [],
      reviewerNote: 'Resubmitted changes queued for Super Admin re-check.',
      timeline: const [
        VendorTimelineEvent(
          key: 'submitted',
          title: 'Application Submitted',
          subtitle: 'Received by Super Admin compliance queue',
          completed: true,
          timestampLabel: 'Earlier',
        ),
        VendorTimelineEvent(
          key: 'under_review',
          title: 'Resubmitted — Under Review',
          subtitle: 'Super Admin is reviewing your updated documents',
          completed: true,
          timestampLabel: 'Just now',
        ),
        VendorTimelineEvent(
          key: 'decision',
          title: 'Final Approval & Vendor Hub Unlock',
          subtitle: 'RBAC seller listing enabled upon approval',
          completed: false,
        ),
      ],
    );
    return _app;
  }

  @override
  Future<VendorInquiryModel> submitGeneralInquiry({
    required String name,
    required String phone,
    required String businessType,
    required String city,
    required String message,
    CancelToken? cancelToken,
  }) async {
    return VendorInquiryModel(
      ticketId: '#VQ-${2090 + (_seq % 90)}',
      name: name.trim(),
      phone: phone.trim(),
      businessType: businessType.trim(),
      city: city.trim(),
      message: message.trim(),
    );
  }

  @override
  Future<VendorApplicationModel> debugSwitchStatus(
    VendorApplicationStatus nextStatus, {
    String note = '',
  }) async {
    if (!kDebugMode) return _app;

    final ref =
        _app.referenceCode.isNotEmpty ? _app.referenceCode : '#OJ-$_seq';
    final appId =
        _app.applicationId.isNotEmpty ? _app.applicationId : 'vapp_$_seq';

    switch (nextStatus) {
      case VendorApplicationStatus.underReview:
        _app = _app.copyWith(
          applicationId: appId,
          referenceCode: ref,
          status: VendorApplicationStatus.underReview,
          canListProducts: false,
          reviewerNote:
              note.isNotEmpty ? note : 'Assigned to Super Admin KYC Officer.',
          timeline: const [
            VendorTimelineEvent(
              key: 'submitted',
              title: 'Application Submitted',
              subtitle: 'Received in compliance queue',
              completed: true,
            ),
            VendorTimelineEvent(
              key: 'under_review',
              title: 'Under Super Admin Review',
              subtitle: 'Checking GSTIN, PAN & bank proof',
              completed: true,
            ),
            VendorTimelineEvent(
              key: 'decision',
              title: 'Final Decision',
              subtitle: 'Pending officer sign-off',
              completed: false,
            ),
          ],
        );
        break;
      case VendorApplicationStatus.actionRequired:
        _app = _app.copyWith(
          applicationId: appId,
          referenceCode: ref,
          status: VendorApplicationStatus.actionRequired,
          canListProducts: false,
          reviewerNote: note.isNotEmpty
              ? note
              : 'GST address mismatch — please upload updated GST certificate.',
          requiredFixes: const [
            VendorRequiredFixItem(
              fieldKey: 'gst_cert',
              stepIndex: 3,
              title: 'GST Registration Certificate',
              reason:
                  'Store street address does not match GST principal place of business.',
            ),
          ],
          queries: [
            ..._app.queries,
            const VendorQueryMessage(
              id: 'vq_admin_fix',
              senderRole: 'super_admin',
              senderName: 'Super Admin Reviewer',
              message:
                  'Hi! Please upload your updated GST certificate or align the store address in Step 2, then resubmit.',
              createdAtLabel: 'Just now',
              isRead: false,
            ),
          ],
        );
        break;
      case VendorApplicationStatus.approved:
        _app = _app.copyWith(
          applicationId: appId,
          referenceCode: ref,
          status: VendorApplicationStatus.approved,
          canListProducts: true,
          requiredFixes: const [],
          reviewerNote: note.isNotEmpty
              ? note
              : 'Approved by Super Admin! Your Vendor Hub is now unlocked.',
          timeline: const [
            VendorTimelineEvent(
              key: 'submitted',
              title: 'Application Submitted',
              subtitle: 'Received in compliance queue',
              completed: true,
            ),
            VendorTimelineEvent(
              key: 'under_review',
              title: 'KYC & Bank Verified',
              subtitle: 'All compliance checks passed',
              completed: true,
            ),
            VendorTimelineEvent(
              key: 'decision',
              title: 'Approved by Super Admin',
              subtitle: 'Seller listing & dark-store catalog enabled',
              completed: true,
            ),
          ],
        );
        break;
      case VendorApplicationStatus.rejected:
        _app = _app.copyWith(
          applicationId: appId,
          referenceCode: ref,
          status: VendorApplicationStatus.rejected,
          canListProducts: false,
          reapplyAfterDate: '15 Jan 2027',
          reviewerNote: note.isNotEmpty
              ? note
              : 'GSTIN was inactive during Super Admin verification.',
        );
        break;
      default:
        _app = _app.copyWith(
          applicationId: appId,
          referenceCode: ref,
          status: nextStatus,
          canListProducts: false,
        );
        break;
    }
    return _app;
  }
}

class RemoteVendorOnboardingRepository implements VendorOnboardingRepository {
  RemoteVendorOnboardingRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<VendorOnboardingConfig> fetchConfig({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _apiClient.getCached<VendorOnboardingConfig>(
      cacheKey: 'vendor:onboarding:config',
      path: ApiConstants.vendorOnboardingConfig,
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (raw) => VendorOnboardingConfig.fromJson(
        raw is Map ? Map<String, dynamic>.from(raw) : const {},
      ),
    );
  }

  @override
  Future<VendorApplicationModel> fetchMyApplication({
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.get(
      ApiConstants.vendorApplicationsMe,
      cancelToken: cancelToken,
    );
    return VendorApplicationModel.fromJson(
      res.data is Map ? Map<String, dynamic>.from(res.data as Map) : const {},
    );
  }

  @override
  Future<VendorApplicationModel> saveDraft(
    VendorApplicationModel draft, {
    String? rawAccountNumber,
    CancelToken? cancelToken,
  }) async {
    final payload = draft.toPayloadJson(rawAccountNumber: rawAccountNumber);
    final res = draft.applicationId.isEmpty
        ? await _apiClient.post(
            ApiConstants.vendorApplicationsDraft,
            data: payload,
            cancelToken: cancelToken,
          )
        : await _apiClient.patch(
            ApiConstants.vendorApplicationDraftById(draft.applicationId),
            data: payload,
            cancelToken: cancelToken,
          );
    return VendorApplicationModel.fromJson(
      res.data is Map ? Map<String, dynamic>.from(res.data as Map) : const {},
    );
  }

  @override
  Future<VendorApplicationModel> submitApplication(
    VendorApplicationModel application, {
    required String idempotencyKey,
    String? rawAccountNumber,
    CancelToken? cancelToken,
  }) async {
    final res = await DioClient.dio.post(
      ApiConstants.vendorApplications,
      data: application.toPayloadJson(rawAccountNumber: rawAccountNumber),
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      cancelToken: cancelToken,
    );
    return VendorApplicationModel.fromJson(
      res.data is Map ? Map<String, dynamic>.from(res.data as Map) : const {},
    );
  }

  @override
  Future<VendorUploadedDoc> uploadDocument({
    required String applicationId,
    required VendorUploadedDoc doc,
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final form = FormData.fromMap({
      'docType': doc.docType,
      if (doc.localPath.isNotEmpty)
        'file': await MultipartFile.fromFile(
          doc.localPath,
          filename: doc.fileName,
        ),
    });
    final res = await DioClient.dio.post(
      ApiConstants.vendorApplicationDocuments(applicationId),
      data: form,
      onSendProgress: (sent, total) {
        if (total > 0) onProgress?.call(sent / total);
      },
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    return doc.copyWith(
      uploadState: VendorDocUploadState.uploaded,
      progress: 1.0,
      remoteUrl: '${map['remoteUrl'] ?? ''}',
    );
  }

  @override
  Future<List<VendorQueryMessage>> fetchQueries(
    String applicationId, {
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.get(
      ApiConstants.vendorApplicationQueries(applicationId),
      cancelToken: cancelToken,
    );
    final list = res.data is Map
        ? ((res.data as Map)['queries'] as List<dynamic>? ?? const [])
        : (res.data as List<dynamic>? ?? const []);
    return list
        .whereType<Map>()
        .map((e) => VendorQueryMessage.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  @override
  Future<VendorQueryMessage> sendQueryMessage({
    required String applicationId,
    required String message,
    String attachmentName = '',
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.vendorApplicationQueries(applicationId),
      data: {
        'message': message,
        if (attachmentName.isNotEmpty) 'attachmentName': attachmentName,
      },
      cancelToken: cancelToken,
    );
    return VendorQueryMessage.fromJson(
      res.data is Map ? Map<String, dynamic>.from(res.data as Map) : const {},
    );
  }

  @override
  Future<VendorApplicationModel> resubmitApplication(
    VendorApplicationModel updated, {
    String? rawAccountNumber,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.vendorApplicationResubmit(updated.applicationId),
      data: updated.toPayloadJson(rawAccountNumber: rawAccountNumber),
      cancelToken: cancelToken,
    );
    return VendorApplicationModel.fromJson(
      res.data is Map ? Map<String, dynamic>.from(res.data as Map) : const {},
    );
  }

  @override
  Future<VendorInquiryModel> submitGeneralInquiry({
    required String name,
    required String phone,
    required String businessType,
    required String city,
    required String message,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.vendorInquiries,
      data: {
        'name': name,
        'phone': phone,
        'businessType': businessType,
        'city': city,
        'message': message,
      },
      cancelToken: cancelToken,
    );
    return VendorInquiryModel.fromJson(
      res.data is Map ? Map<String, dynamic>.from(res.data as Map) : const {},
    );
  }

  @override
  Future<VendorApplicationModel> debugSwitchStatus(
    VendorApplicationStatus nextStatus, {
    String note = '',
  }) =>
      fetchMyApplication();
}
