import 'package:cartify/data/repositories/catalog_repository.dart';
import 'package:cartify/features/shop/models/banner_model.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// GetX facade delegating promotional banner retrieval to [CatalogRepository].
class BannerRepository extends GetxController {
  BannerRepository({CatalogRepository? repository})
      : _repository = repository ?? CatalogRepositoryProvider.create();

  static BannerRepository get instance => Get.find();

  final CatalogRepository _repository;

  Future<List<BannerModel>> fetchBanners({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _repository.getBanners(
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
    );
  }
}
