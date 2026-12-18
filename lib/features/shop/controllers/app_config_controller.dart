import 'package:cartify/data/repositories/app_config_repository.dart';
import 'package:cartify/features/shop/models/app_config_model.dart';
import 'package:get/get.dart';

/// Global reactive configuration controller backed by [AppConfigRepository].
class AppConfigController extends GetxController {
  AppConfigController({AppConfigRepository? repository})
      : _repository = repository ?? AppConfigRepositoryProvider.create();

  static AppConfigController get instance => Get.find();

  static AppConfigController get orRegister =>
      Get.isRegistered<AppConfigController>()
          ? instance
          : Get.put(AppConfigController());

  final AppConfigRepository _repository;

  final Rx<AppConfigModel> config = AppConfigModel.empty.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final syncSnapshot = _repository.getCachedSync();
    if (syncSnapshot != null) {
      config.value = syncSnapshot;
    } else {
      loadConfig();
    }
  }

  Future<void> loadConfig({bool forceRefresh = false}) async {
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';
      final fetched = await _repository.fetchConfig(forceRefresh: forceRefresh);
      config.value = fetched;
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  String formatPrice(double value) => config.value.formatPrice(value);
}
