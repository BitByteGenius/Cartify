import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/common_widget/widgets/login_singup/loaders/network_manager.dart';
import 'package:cartify/data/repositories/address_repository.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/features/personalization/models/address_model.dart';
import 'package:cartify/utils/popups/full_screen_loader.dart';
import 'package:get/get.dart';

class AddressController extends GetxController {
  static AddressController get instance => Get.find();

  final AddressRepository _repository = AddressRepository.instance;

  /// Page Loading
  final RxBool isLoading = false.obs;

  /// User Addresses
  final RxList<AddressModel> addresses = <AddressModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAddresses();
  }

  /// ========================================
  /// FETCH ALL ADDRESSES
  /// ========================================
  Future<void> fetchAddresses() async {
    if (!AuthenticationRepo.instance.isLoggedIn ||
        AuthenticationRepo.instance.isMockSession) {
      if (!AuthenticationRepo.instance.isLoggedIn) {
        addresses.clear();
      }
      return;
    }

    try {
      isLoading.value = true;

      final result = await _repository.getAddresses();
      addresses.assignAll(result);
    } catch (e) {
      TLoaders.errorSnackBar(
        title: "Oh Snap!",
        message: e.toString(),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// ========================================
  /// ADD ADDRESS
  /// ========================================
  Future<void> addAddress(AddressModel address) async {
    try {
      TFullScreenLoader.openLoadingDialog("Saving address...");

      final isConnected =
          await NetworkManager.instance.isConnected();

      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      await _repository.addAddress(address);

      await fetchAddresses();

      TFullScreenLoader.stopLoading();

      Get.back();

      TLoaders.successSnackBar(
        title: "Success",
        message: "Address added successfully.",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();

      TLoaders.errorSnackBar(
        title: "Oh Snap!",
        message: e.toString(),
      );
    }
  }

  /// ========================================
  /// UPDATE ADDRESS
  /// ========================================
  Future<void> updateAddress(AddressModel address) async {
    try {
      TFullScreenLoader.openLoadingDialog("Updating address...");

      final isConnected =
          await NetworkManager.instance.isConnected();

      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      await _repository.updateAddress(address);

      await fetchAddresses();

      TFullScreenLoader.stopLoading();

      Get.back();

      TLoaders.successSnackBar(
        title: "Success",
        message: "Address updated successfully.",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();

      TLoaders.errorSnackBar(
        title: "Oh Snap!",
        message: e.toString(),
      );
    }
  }

  /// ========================================
  /// DELETE ADDRESS
  /// ========================================
  Future<void> deleteAddress(String id) async {
    try {
      TFullScreenLoader.openLoadingDialog("Deleting address...");

      final isConnected =
          await NetworkManager.instance.isConnected();

      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      await _repository.deleteAddress(id);

      await fetchAddresses();

      TFullScreenLoader.stopLoading();

      TLoaders.successSnackBar(
        title: "Success",
        message: "Address deleted successfully.",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();

      TLoaders.errorSnackBar(
        title: "Oh Snap!",
        message: e.toString(),
      );
    }
  }

  /// ========================================
  /// SELECT DEFAULT ADDRESS
  /// ========================================
  Future<void> selectAddress(String id) async {
    try {
      TFullScreenLoader.openLoadingDialog("Updating default address...");

      final isConnected =
          await NetworkManager.instance.isConnected();

      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      await _repository.selectAddress(id);

      await fetchAddresses();

      TFullScreenLoader.stopLoading();

      TLoaders.successSnackBar(
        title: "Success",
        message: "Default address updated.",
      );
    } catch (e) {
      TFullScreenLoader.stopLoading();

      TLoaders.errorSnackBar(
        title: "Oh Snap!",
        message: e.toString(),
      );
    }
  }
}