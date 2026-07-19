import 'package:cartify/data/services/address_api_service.dart';
import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:get/get.dart';

class AddressRepository extends GetxController {
  static AddressRepository get instance => Get.find();

  final AddressApi _api = AddressApi.instance;

  /// ========================================
  /// GET ALL ADDRESSES
  /// ========================================
  Future<List<AddressModel>> getAddresses() async {
    final response = await _api.getAddresses();

    if (response.data["success"] == true) {
      final List<dynamic> data = response.data["data"];

      return data
          .map(
            (e) => AddressModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();
    }

    return [];
  }

  /// ========================================
  /// ADD ADDRESS
  /// ========================================
  Future<void> addAddress(AddressModel address) async {
    final response = await _api.addAddress(address.toJson());

    if (response.data["success"] != true) {
      throw Exception(response.data["message"]);
    }
  }

  /// ========================================
  /// UPDATE ADDRESS
  /// ========================================
  Future<void> updateAddress(AddressModel address) async {
    final response = await _api.updateAddress(
      address.id,
      address.toJson(),
    );

    if (response.data["success"] != true) {
      throw Exception(response.data["message"]);
    }
  }

  /// ========================================
  /// DELETE ADDRESS
  /// ========================================
  Future<void> deleteAddress(String id) async {
    final response = await _api.deleteAddress(id);

    if (response.data["success"] != true) {
      throw Exception(response.data["message"]);
    }
  }

  /// ========================================
  /// SELECT DEFAULT ADDRESS
  /// ========================================
  Future<void> selectAddress(String id) async {
    final response = await _api.selectAddress(id);

    if (response.data["success"] != true) {
      throw Exception(response.data["message"]);
    }
  }
}