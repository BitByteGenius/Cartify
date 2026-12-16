// import 'package:cartify/data/repositories/address_repository.dart';
// import 'package:cartify/features/personalization/models/address_model.dart';
// import 'package:get/get.dart';

// class AddressController extends GetxController {
//   static AddressController get instance => Get.find();

//   final AddressRepository _repository = AddressRepository.instance;


//   /// ========================================
//   /// LOADING STATE
//   /// Indicates whether an API request is
//   /// currently in progress.
//   /// ========================================
//   final RxBool isLoading = false.obs;

//   /// ========================================
//   /// ADDRESS LIST
//   /// Stores all addresses of the currently
//   /// authenticated user.
//   /// ========================================
//   final RxList<AddressModel> addresses = <AddressModel>[].obs;

//   @override
//   void onInit() {
//     super.onInit();
//     fetchAddresses();
//   }

//   /// ========================================
//   /// FETCH ALL ADDRESSES
//   ///
//   /// Retrieves all saved addresses from the
//   /// backend and updates the observable list.
//   /// ========================================
//   Future<void> fetchAddresses() async {
//     try {
//       isLoading.value = true;

//       final result = await _repository.getAddresses();

//       addresses.assignAll(result);
//     } catch (e) {
//       Get.snackbar(
//         "Error",
//         e.toString(),
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   /// ========================================
//   /// ADD NEW ADDRESS
//   ///
//   /// Sends a new address to the backend,
//   /// refreshes the address list, and closes
//   /// the Add Address screen.
//   /// ========================================
//   Future<void> addAddress(AddressModel address) async {
//     try {
//       isLoading.value = true;

//       await _repository.addAddress(address);

//       await fetchAddresses();

//       Get.back();

//       Get.snackbar(
//         "Success",
//         "Address added successfully.",
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } catch (e) {
//       Get.snackbar(
//         "Error",
//         e.toString(),
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   /// ========================================
//   /// UPDATE ADDRESS
//   ///
//   /// Updates an existing address, refreshes
//   /// the address list, and closes the Edit
//   /// Address screen.
//   /// ========================================
//   Future<void> updateAddress(AddressModel address) async {
//     try {
//       isLoading.value = true;

//       await _repository.updateAddress(address);

//       await fetchAddresses();

//       Get.back();

//       Get.snackbar(
//         "Success",
//         "Address updated successfully.",
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } catch (e) {
//       Get.snackbar(
//         "Error",
//         e.toString(),
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   /// ========================================
//   /// DELETE ADDRESS
//   ///
//   /// Deletes the selected address from the
//   /// backend and refreshes the address list.
//   /// ========================================
//   Future<void> deleteAddress(String id) async {
//     try {
//       isLoading.value = true;

//       await _repository.deleteAddress(id);

//       await fetchAddresses();

//       Get.snackbar(
//         "Success",
//         "Address deleted successfully.",
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } catch (e) {
//       Get.snackbar(
//         "Error",
//         e.toString(),
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   /// ========================================
//   /// SELECT DEFAULT ADDRESS
//   ///
//   /// Marks the selected address as the
//   /// default shipping address and refreshes
//   /// the address list.
//   /// ========================================
//   Future<void> selectAddress(String id) async {
//     try {
//       isLoading.value = true;

//       await _repository.selectAddress(id);

//       await fetchAddresses();
//     } catch (e) {
//       Get.snackbar(
//         "Error",
//         e.toString(),
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }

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