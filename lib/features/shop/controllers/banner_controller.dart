import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/banner_repository.dart';
import 'package:cartify/features/shop/models/banner_model.dart';
import 'package:get/get.dart';

class BannerController extends GetxController {
  static BannerController get instance => Get.find();

  final isLoading = false.obs;
  final carousalCurrentIndex = 0.obs;
  final RxList<BannerModel> banners = <BannerModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchBanners();
  }

  void updatePageIndicator(int index) {
    carousalCurrentIndex.value = index;
  }

  /// Fetch active promotional banners from API (with dummy fallback when enabled).
  Future<void> fetchBanners() async {
    try {
      isLoading.value = true;
      final bannerRepo = Get.isRegistered<BannerRepository>()
          ? BannerRepository.instance
          : Get.put(BannerRepository());
      final fetched = await bannerRepo.fetchBanners();
      banners.assignAll(fetched);
    } catch (e) {
      TLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
