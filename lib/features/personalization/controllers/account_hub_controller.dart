import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/data/repositories/profile_repository.dart';
import 'package:cartify/features/authentication/models/usermodel.dart';
import 'package:cartify/features/authentication/screens/login/oji_kart_login_screen.dart';
import 'package:cartify/features/personalization/controllers/theme_controller.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/personalization/models/account_hub_models.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/cart_controller.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// GetX controller powering the redesigned Account Hub:
/// - Server-driven menu sections, quick-action counts & preferences
/// - Genuinely wired Image Quality / Data Saver mode
/// - Help FAQs & Support Ticket submission
/// - Play-compliant OTP re-verified Account Deletion & Logout
class AccountHubController extends GetxController {
  AccountHubController({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepositoryProvider.create();

  static AccountHubController get instance => Get.find();

  static AccountHubController get orRegister =>
      Get.isRegistered<AccountHubController>()
          ? Get.find<AccountHubController>()
          : Get.put(AccountHubController());

  /// Global helper so image widgets across OjiKart can scale `memCacheWidth`
  /// according to user's selected `ImageQualityMode`.
  static ImageQualityMode get currentImageQuality {
    if (Get.isRegistered<AccountHubController>()) {
      return Get.find<AccountHubController>().preferences.value.imageQualityMode;
    }
    return ImageQualityMode.auto;
  }

  final ProfileRepository _repository;

  final Rx<AccountProfileModel?> profile = Rx<AccountProfileModel?>(null);
  final RxList<AccountMenuSectionModel> menuSections =
      <AccountMenuSectionModel>[].obs;
  final Rx<AccountUiLabels> uiLabels = const AccountUiLabels().obs;
  final RxList<SupportFaqModel> faqs = <SupportFaqModel>[].obs;
  final RxList<SupportTicketModel> tickets = <SupportTicketModel>[].obs;
  final RxList<Map<String, dynamic>> savedPayments =
      <Map<String, dynamic>>[].obs;
  final Rx<AccountPreferenceModel> preferences =
      const AccountPreferenceModel().obs;

  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isUpdatingProfile = false.obs;
  final RxBool isDeletingAccount = false.obs;

  CancelToken? _cancelToken;
  bool _loadedOnce = false;

  @override
  void onInit() {
    super.onInit();
    final themeCtrl = ThemeController.orRegister;
    themeCtrl.onSyncRemote = (themePayload) async {
      final auth = Get.isRegistered<AuthenticationRepo>()
          ? AuthenticationRepo.instance
          : null;
      if (auth != null && auth.isLoggedIn) {
        final next = preferences.value.copyWith(themePreference: themePayload);
        preferences.value = next;
        await _repository.updatePreferences(next);
      }
    };
    loadAccountHub();
  }

  @override
  void onClose() {
    _cancelToken?.cancel('disposed');
    super.onClose();
  }

  Future<void> ensureLoaded() async {
    if (_loadedOnce && profile.value != null) return;
    await loadAccountHub();
  }

  Future<void> loadAccountHub({bool forceRefresh = false}) async {
    _cancelToken?.cancel('superseded');
    final token = CancelToken();
    _cancelToken = token;

    if (!_loadedOnce || menuSections.isEmpty) {
      isLoading.value = true;
    }
    hasError.value = false;
    errorMessage.value = '';

    try {
      final results = await Future.wait([
        _repository.fetchProfile(forceRefresh: forceRefresh, cancelToken: token),
        _repository.fetchMenuConfig(
          forceRefresh: forceRefresh,
          cancelToken: token,
        ),
        _repository.fetchPreferences(cancelToken: token),
        _repository.fetchSupportTickets(cancelToken: token),
      ]);
      if (isClosed) return;

      final fetchedProfile = results[0] as AccountProfileModel;
      final menuRes = results[1] as AccountHubMenuResponse;
      final fetchedPrefs = results[2] as AccountPreferenceModel;
      final fetchedTickets = results[3] as List<SupportTicketModel>;

      // Merge logged-in UserController details cleanly when available.
      final userCtrl = UserController.orRegister;
      final u = userCtrl.user.value;
      final mergedProfile = fetchedProfile.copyWith(
        id: u.id.isNotEmpty ? u.id : fetchedProfile.id,
        name: u.fullName.trim().isNotEmpty ? u.fullName.trim() : fetchedProfile.name,
        phone: u.phoneNumber.isNotEmpty ? u.phoneNumber : fetchedProfile.phone,
        email: u.email.isNotEmpty ? u.email : fetchedProfile.email,
        avatarUrl: u.profilePicture.isNotEmpty
            ? u.profilePicture
            : fetchedProfile.avatarUrl,
      );

      profile.value = mergedProfile;
      menuSections.assignAll(_filterSectionsByFlags(menuRes.sections));
      uiLabels.value = menuRes.uiLabels;
      faqs.assignAll(menuRes.faqs);
      savedPayments.assignAll(menuRes.savedPayments);
      preferences.value = fetchedPrefs;
      tickets.assignAll(fetchedTickets);

      if (fetchedPrefs.themePreference.isNotEmpty) {
        ThemeController.orRegister
            .applyRemotePreference(fetchedPrefs.themePreference);
      }
      _loadedOnce = true;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel || isClosed) return;
      hasError.value = true;
      errorMessage.value = e.message ?? 'Failed to load account';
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

  List<AccountMenuSectionModel> _filterSectionsByFlags(
    List<AccountMenuSectionModel> raw,
  ) {
    final cfg = AppConfigController.orRegister.config.value;
    bool isFlagEnabled(String flag) {
      switch (flag) {
        case 'enableReferAndEarn':
          return cfg.enableReferAndEarn;
        case 'enableMultiLanguage':
          return cfg.enableMultiLanguage;
        default:
          return true;
      }
    }

    return raw
        .map(
          (sec) => AccountMenuSectionModel(
            sectionKey: sec.sectionKey,
            title: sec.title,
            order: sec.order,
            items: sec.items
                .where((item) =>
                    item.featureFlag.isEmpty || isFlagEnabled(item.featureFlag))
                .toList(growable: false),
          ),
        )
        .where((sec) => sec.items.isNotEmpty)
        .toList(growable: false);
  }

  Future<void> updateProfileDetails({
    required String name,
    required String email,
    String? dob,
  }) async {
    isUpdatingProfile.value = true;
    try {
      final updated = await _repository.updateProfile(
        name: name,
        email: email,
        dob: dob,
      );
      profile.value = updated;

      final parts = name.trim().split(RegExp(r'\s+'));
      final first = parts.isNotEmpty ? parts.first : '';
      final last = parts.length > 1 ? parts.sublist(1).join(' ') : '';
      final prevUser = UserController.orRegister.user.value;
      UserController.orRegister.user.value = UserModel(
        id: prevUser.id,
        firstName: first,
        lastName: last,
        email: email.trim().isNotEmpty ? email.trim() : prevUser.email,
        username: prevUser.username,
        phoneNumber: prevUser.phoneNumber,
        profilePicture: prevUser.profilePicture,
        addresses: prevUser.addresses,
      );

      TLoaders.customToast(message: 'Profile updated');
    } finally {
      isUpdatingProfile.value = false;
    }
  }

  Future<void> updatePreferences(AccountPreferenceModel next) async {
    final prev = preferences.value;
    preferences.value = next;
    try {
      final synced = await _repository.updatePreferences(next);
      preferences.value = synced;
    } catch (_) {
      preferences.value = prev;
      TLoaders.customToast(message: 'Could not update preference');
    }
  }

  Future<void> setImageQuality(ImageQualityMode mode) async {
    await updatePreferences(preferences.value.copyWith(imageQualityMode: mode));
  }

  Future<SupportTicketModel> submitSupportTicket({
    required String subject,
    required String message,
  }) async {
    final ticket = await _repository.submitSupportTicket(
      subject: subject,
      message: message,
    );
    tickets.insert(0, ticket);
    return ticket;
  }

  Future<AccountDeletionResult> requestAccountDeletion({
    required String otpCode,
    required String reason,
  }) async {
    isDeletingAccount.value = true;
    try {
      final result = await _repository.requestAccountDeletion(
        otpCode: otpCode,
        reason: reason,
      );
      await _wipeLocalSessionState();
      return result;
    } finally {
      isDeletingAccount.value = false;
    }
  }

  Future<void> logout() async {
    await _wipeLocalSessionState();
    Get.offAll(() => const OjiKartLoginScreen());
  }

  Future<void> _wipeLocalSessionState() async {
    if (Get.isRegistered<AuthenticationRepo>()) {
      await AuthenticationRepo.instance.logout();
    }
    if (Get.isRegistered<CartController>()) {
      CartController.instance.cartItems.clear();
    }
    await THiveStorage.clearCart();
    await THiveStorage.clearUserProfile();
  }
}
