import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/data/repositories/order_repository.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/models/order_model.dart';
import 'package:get/get.dart';

class OrderController extends GetxController {
  static OrderController get instance => Get.find();

  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<OrderModel> orders = <OrderModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      final repo = Get.isRegistered<OrderRepository>()
          ? OrderRepository.instance
          : Get.put(OrderRepository());
      final userId = Get.isRegistered<UserController>()
          ? UserController.instance.user.value.id
          : AuthenticationRepo.instance.isLoggedIn
              ? (AuthenticationRepo.instance.currentUser?['_id'] ?? '').toString()
              : 'guest';

      final fetched = await repo.fetchUserOrders(userId);
      orders.assignAll(fetched);
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
      final cfg = AppConfigController.orRegister.config.value;
      TLoaders.warningSnackBar(
        title: cfg.myOrdersTitle,
        message: e.toString(),
      );
    } finally {
      isLoading.value = false;
    }
  }
}
