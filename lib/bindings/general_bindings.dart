import 'package:cartify/common_widget/widgets/login_singup/loaders/network_manager.dart';
import 'package:cartify/data/repositories/address_repository.dart';
import 'package:cartify/features/personalization/controllers/address_controller.dart';
import 'package:get/get.dart';

class GeneralBindings extends Bindings {
  @override
  void dependencies() {
    // Network
    Get.put(NetworkManager());

    // Address Module
    Get.lazyPut<AddressRepository>(() => AddressRepository());
    Get.lazyPut<AddressController>(() => AddressController());
  }
}