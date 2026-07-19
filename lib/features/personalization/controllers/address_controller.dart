import 'package:cartify/data/repositories/address_repository.dart';
import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:get/get.dart';

class AddressController extends GetxController {
  static AddressController get instance => Get.find();

  final AddressRepository _repository = AddressRepository.instance;


  /// ========================================
  /// LOADING STATE
  /// Indicates whether an API request is
  /// currently in progress.
  /// ========================================
  final RxBool isLoading = false.obs;

  /// ========================================
  /// ADDRESS LIST
  /// Stores all addresses of the currently
  /// authenticated user.
  /// ========================================
  final RxList<AddressModel> addresses = <AddressModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAddresses();
  }

  /// ========================================
  /// FETCH ALL ADDRESSES
  ///
  /// Retrieves all saved addresses from the
  /// backend and updates the observable list.
  /// ========================================
  Future<void> fetchAddresses() async {
    try {
      isLoading.value = true;

      final result = await _repository.getAddresses();

      addresses.assignAll(result);
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// ========================================
  /// ADD NEW ADDRESS
  ///
  /// Sends a new address to the backend,
  /// refreshes the address list, and closes
  /// the Add Address screen.
  /// ========================================
  Future<void> addAddress(AddressModel address) async {
    try {
      isLoading.value = true;

      await _repository.addAddress(address);

      await fetchAddresses();

      Get.back();

      Get.snackbar(
        "Success",
        "Address added successfully.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// ========================================
  /// UPDATE ADDRESS
  ///
  /// Updates an existing address, refreshes
  /// the address list, and closes the Edit
  /// Address screen.
  /// ========================================
  Future<void> updateAddress(AddressModel address) async {
    try {
      isLoading.value = true;

      await _repository.updateAddress(address);

      await fetchAddresses();

      Get.back();

      Get.snackbar(
        "Success",
        "Address updated successfully.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// ========================================
  /// DELETE ADDRESS
  ///
  /// Deletes the selected address from the
  /// backend and refreshes the address list.
  /// ========================================
  Future<void> deleteAddress(String id) async {
    try {
      isLoading.value = true;

      await _repository.deleteAddress(id);

      await fetchAddresses();

      Get.snackbar(
        "Success",
        "Address deleted successfully.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// ========================================
  /// SELECT DEFAULT ADDRESS
  ///
  /// Marks the selected address as the
  /// default shipping address and refreshes
  /// the address list.
  /// ========================================
  Future<void> selectAddress(String id) async {
    try {
      isLoading.value = true;

      await _repository.selectAddress(id);

      await fetchAddresses();
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}