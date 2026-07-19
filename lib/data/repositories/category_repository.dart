import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:get/get.dart';

class CategoryRepository extends GetxController {
  static CategoryRepository get instance => Get.find();

  final NetworkService _networkService = NetworkService();

  /// Get all categories
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final response = await _networkService.get(ApiConstants.categories);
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

      return list.map((doc) => CategoryModel.fromJson(Map<String, dynamic>.from(doc), doc['id'] ?? doc['_id'] ?? '')).toList();
    } catch (e) {
      throw 'Something went wrong while fetching categories: $e';
    }
  }

  /// Upload Categories stub (not required for REST migration, keep empty)
  Future<void> uploadDummyData(List<CategoryModel> categories) async {
    return;
  }  
}
