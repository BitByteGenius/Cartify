import 'package:cartify/data/repositories/catalog_repository.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// GetX facade delegating storefront category retrieval to [CatalogRepository].
class CategoryRepository extends GetxController {
  CategoryRepository({CatalogRepository? repository})
      : _repository = repository ?? CatalogRepositoryProvider.create();

  static CategoryRepository get instance => Get.find();

  final CatalogRepository _repository;

  Future<List<CategoryModel>> getAllCategories({
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) {
    return _repository.getCategories(
      forceRefresh: forceRefresh,
      cancelToken: cancelToken,
    );
  }
}
