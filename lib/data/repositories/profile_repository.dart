import 'package:cartify/common/network/api_client.dart';
import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/core/config/app_env.dart';
import 'package:cartify/data/mock/mock_account_and_vendor_payload.dart';
import 'package:cartify/features/personalization/models/account_hub_models.dart';
import 'package:dio/dio.dart';

/// Abstract API-driven repository for OjiKart Account Hub, Preferences,
/// Support Tickets, and Play-compliant Account Deletion.
abstract class ProfileRepository {
  Future<AccountProfileModel> fetchProfile({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<AccountProfileModel> updateProfile({
    required String name,
    required String email,
    String? dob,
    String? avatarUrl,
    CancelToken? cancelToken,
  });

  Future<AccountHubMenuResponse> fetchMenuConfig({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<AccountPreferenceModel> fetchPreferences({CancelToken? cancelToken});

  Future<AccountPreferenceModel> updatePreferences(
    AccountPreferenceModel prefs, {
    CancelToken? cancelToken,
  });

  Future<List<SupportTicketModel>> fetchSupportTickets({
    CancelToken? cancelToken,
  });

  Future<SupportTicketModel> submitSupportTicket({
    required String subject,
    required String message,
    CancelToken? cancelToken,
  });

  Future<AccountDeletionResult> requestAccountDeletion({
    required String otpCode,
    required String reason,
    CancelToken? cancelToken,
  });
}

class ProfileRepositoryProvider {
  ProfileRepositoryProvider._();

  static ProfileRepository create({ApiClient? apiClient}) {
    if (AppEnv.useMockApi) {
      return MockProfileRepository();
    }
    return RemoteProfileRepository(apiClient ?? ApiClient.instance);
  }
}

class MockProfileRepository implements ProfileRepository {
  AccountProfileModel _profile =
      AccountProfileModel.fromJson(mockAccountProfileJson);
  AccountPreferenceModel _prefs = const AccountPreferenceModel();
  final List<SupportTicketModel> _tickets = mockSupportTicketsJson
      .map(SupportTicketModel.fromJson)
      .toList();

  @override
  Future<AccountProfileModel> fetchProfile({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async =>
      _profile;

  @override
  Future<AccountProfileModel> updateProfile({
    required String name,
    required String email,
    String? dob,
    String? avatarUrl,
    CancelToken? cancelToken,
  }) async {
    _profile = _profile.copyWith(
      name: name.trim(),
      email: email.trim(),
      dob: dob,
      avatarUrl: avatarUrl,
    );
    return _profile;
  }

  @override
  Future<AccountHubMenuResponse> fetchMenuConfig({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final sections = mockAccountMenuSectionsJson
        .map(AccountMenuSectionModel.fromJson)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return AccountHubMenuResponse(
      sections: sections,
      uiLabels: AccountUiLabels.fromJson(mockAccountUiLabelsJson),
      faqs: mockSupportFaqsJson.map(SupportFaqModel.fromJson).toList(),
      savedPayments: mockSavedPaymentsJson,
    );
  }

  @override
  Future<AccountPreferenceModel> fetchPreferences({
    CancelToken? cancelToken,
  }) async =>
      _prefs;

  @override
  Future<AccountPreferenceModel> updatePreferences(
    AccountPreferenceModel prefs, {
    CancelToken? cancelToken,
  }) async {
    _prefs = prefs;
    return _prefs;
  }

  @override
  Future<List<SupportTicketModel>> fetchSupportTickets({
    CancelToken? cancelToken,
  }) async =>
      List<SupportTicketModel>.unmodifiable(_tickets);

  @override
  Future<SupportTicketModel> submitSupportTicket({
    required String subject,
    required String message,
    CancelToken? cancelToken,
  }) async {
    final created = SupportTicketModel(
      id: '#SUP-${500 + _tickets.length}',
      subject: subject.trim(),
      message: message.trim(),
      status: 'Open',
      createdAtLabel: 'Just now',
    );
    _tickets.insert(0, created);
    return created;
  }

  @override
  Future<AccountDeletionResult> requestAccountDeletion({
    required String otpCode,
    required String reason,
    CancelToken? cancelToken,
  }) async {
    if (otpCode.trim().length < 4) {
      throw ArgumentError('Please enter a valid OTP code.');
    }
    return AccountDeletionResult.fromJson({
      'referenceId': 'DEL-${DateTime.now().millisecondsSinceEpoch % 10000}',
    });
  }
}

class RemoteProfileRepository implements ProfileRepository {
  RemoteProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AccountProfileModel> fetchProfile({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _apiClient.getCached<AccountProfileModel>(
      cacheKey: 'account:profile',
      path: ApiConstants.accountProfile,
      ttl: const Duration(minutes: 2),
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (raw) {
        final map = raw is Map
            ? Map<String, dynamic>.from(raw)
            : const <String, dynamic>{};
        return AccountProfileModel.fromJson(map);
      },
    );
  }

  @override
  Future<AccountProfileModel> updateProfile({
    required String name,
    required String email,
    String? dob,
    String? avatarUrl,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.patch(
      ApiConstants.accountProfile,
      data: {
        'name': name,
        'email': email,
        'dob': ?dob,
        'avatarUrl': ?avatarUrl,
      },
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    return AccountProfileModel.fromJson(map);
  }

  @override
  Future<AccountHubMenuResponse> fetchMenuConfig({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _apiClient.getCached<AccountHubMenuResponse>(
      cacheKey: 'account:menu-config',
      path: ApiConstants.accountMenuConfig,
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
      parser: (raw) {
        final map = raw is Map
            ? Map<String, dynamic>.from(raw)
            : const <String, dynamic>{};
        final sections = (map['sections'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map(
              (e) =>
                  AccountMenuSectionModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
        final labelsMap = map['uiLabels'] is Map
            ? Map<String, dynamic>.from(map['uiLabels'] as Map)
            : mockAccountUiLabelsJson;
        final faqs = (map['faqs'] as List<dynamic>? ?? mockSupportFaqsJson)
            .whereType<Map>()
            .map((e) => SupportFaqModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false);
        final payments = (map['savedPayments'] as List<dynamic>? ??
                mockSavedPaymentsJson)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList(growable: false);

        return AccountHubMenuResponse(
          sections: sections,
          uiLabels: AccountUiLabels.fromJson(labelsMap),
          faqs: faqs,
          savedPayments: payments,
        );
      },
    );
  }

  @override
  Future<AccountPreferenceModel> fetchPreferences({
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.get(
      ApiConstants.accountPreferences,
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    return AccountPreferenceModel.fromJson(map);
  }

  @override
  Future<AccountPreferenceModel> updatePreferences(
    AccountPreferenceModel prefs, {
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.patch(
      ApiConstants.accountPreferences,
      data: prefs.toJson(),
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : prefs.toJson();
    return AccountPreferenceModel.fromJson(map);
  }

  @override
  Future<List<SupportTicketModel>> fetchSupportTickets({
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.get(
      ApiConstants.supportTickets,
      cancelToken: cancelToken,
    );
    final list = res.data is Map
        ? ((res.data as Map)['tickets'] as List<dynamic>? ?? const [])
        : (res.data as List<dynamic>? ?? const []);
    return list
        .whereType<Map>()
        .map((e) => SupportTicketModel.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  @override
  Future<SupportTicketModel> submitSupportTicket({
    required String subject,
    required String message,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.supportTickets,
      data: {'subject': subject, 'message': message},
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    return SupportTicketModel.fromJson(map);
  }

  @override
  Future<AccountDeletionResult> requestAccountDeletion({
    required String otpCode,
    required String reason,
    CancelToken? cancelToken,
  }) async {
    final res = await _apiClient.post(
      ApiConstants.accountDeleteRequest,
      data: {'otp': otpCode, 'reason': reason},
      cancelToken: cancelToken,
    );
    final map = res.data is Map
        ? Map<String, dynamic>.from(res.data as Map)
        : const <String, dynamic>{};
    return AccountDeletionResult.fromJson(map);
  }
}
