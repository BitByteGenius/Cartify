import 'package:cartify/common/network/api_constants.dart';
import 'package:cartify/common/network/network_service.dart';
import 'package:cartify/features/shop/models/product_model.dart';
import 'package:get/get.dart';

class ProductRepository extends GetxController {
  static ProductRepository get instance => Get.find();

  final NetworkService _networkService = NetworkService();

  // Get limited featured products for home screen
  Future<List<ProductModel>> getFeaturedProducts() async {
    try {
      final response = await _networkService.get(
        ApiConstants.products,
        queryParameters: {'featured': true, 'limit': 4},
      );
      final dynamic responseData = response.data;

      final List<dynamic> list;
      if (responseData is List) {
        list = responseData;
      } else if (responseData is Map && responseData['data'] is List) {
        list = responseData['data'];
      } else if (responseData is Map && responseData['products'] is List) {
        list = responseData['products'];
      } else {
        list = [];
      }

      return list.map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (e) {
      throw 'Something went wrong while fetching featured products: $e';
    }
  }
}
