import 'package:cartify/data/repositories/home_feed_repository.dart';
import 'package:cartify/features/shop/models/home_feed_model.dart';
import 'package:get/get.dart';

/// Reactive controller managing all Home storefront sections via [HomeFeedRepository].
/// Supports Loading, Success, Empty, and Error + Retry states.
class HomeFeedController extends GetxController {
  HomeFeedController({HomeFeedRepository? repository})
      : _repository = repository ?? HomeFeedRepositoryProvider.create();

  static HomeFeedController get instance => Get.find();

  final HomeFeedRepository _repository;

  final Rx<HomeFeedModel> feed = HomeFeedModel.empty.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final syncSnapshot = _repository.getCachedSync();
    if (syncSnapshot != null) {
      feed.value = syncSnapshot;
    } else {
      loadHomeFeed();
    }
  }

  Future<void> loadHomeFeed({bool forceRefresh = false}) async {
    try {
      if (feed.value.isCompletelyEmpty || forceRefresh) {
        isLoading.value = true;
      }
      hasError.value = false;
      errorMessage.value = '';
      final result = await _repository.fetchHomeFeed(forceRefresh: forceRefresh);
      feed.value = result;
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> retry() => loadHomeFeed(forceRefresh: true);
}
