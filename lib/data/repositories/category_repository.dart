import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/data/dummy/grocery_dummy_data.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:cartify/utils/logging/logger.dart';
import 'package:get/get.dart';

class CategoryRepository extends GetxController {
  static CategoryRepository get instance => Get.find();

  final NetworkService _networkService = NetworkService();

  /// Get all categories from backend API, falling back to [GroceryDummyData]
  /// only when enabled and live data is unavailable.
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final response = await _networkService.get(
        ApiConstants.categories,
        queryParameters: {'active': true},
      );
      final dynamic responseData = response.data;

      final List<dynamic> list;
      if (responseData is List) {
        list = responseData;
      } else if (responseData is Map && responseData['data'] is List) {
        list = responseData['data'];
      } else if (responseData is Map && responseData['categories'] is List) {
        list = responseData['categories'];
      } else {
        list = [];
      }

      final categories = list
          .map(
            (doc) => CategoryModel.fromJson(
              Map<String, dynamic>.from(doc),
              (doc['id'] ?? doc['_id'] ?? '').toString(),
            ),
          )
          .toList();

      if (categories.isNotEmpty) return categories;
      if (GroceryDummyData.enabled) return GroceryDummyData.categories;
      return [];
    } catch (e) {
      if (GroceryDummyData.enabled) {
        TLoggerHelper.warning(
          'Category API unavailable, using GroceryDummyData: $e',
        );
        return GroceryDummyData.categories;
      }
      throw 'Something went wrong while fetching categories: $e';
    }
  }
}
