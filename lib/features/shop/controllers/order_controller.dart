import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/dummy/grocery_dummy_data.dart';
import 'package:cartify/data/repositories/authentication.repo.dart';
import 'package:cartify/data/repositories/order_repository.dart';
import 'package:cartify/features/personalization/controllers/user_controller.dart';
import 'package:cartify/features/shop/models/order_model.dart';
import 'package:cartify/utils/local_storage/hive_storage.dart';
import 'package:get/get.dart';

class OrderController extends GetxController {
  static OrderController get instance => Get.find();

  final RxBool isLoading = false.obs;
  final RxList<OrderModel> orders = <OrderModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;

      if (!AuthenticationRepo.instance.isLoggedIn) {
        final localRaw = THiveStorage.getOrders();
        if (localRaw.isNotEmpty) {
          orders.assignAll(localRaw.map(OrderModel.fromJson).toList());
        } else if (GroceryDummyData.enabled) {
          orders.assignAll(GroceryDummyData.orders);
        } else {
          orders.clear();
        }
        return;
      }

      final repo = Get.isRegistered<OrderRepository>()
          ? OrderRepository.instance
          : Get.put(OrderRepository());
      final userId = Get.isRegistered<UserController>()
          ? UserController.instance.user.value.id
          : '';

      final fetched = await repo.fetchUserOrders(userId);
      orders.assignAll(fetched);
    } catch (e) {
      TLoaders.warningSnackBar(
        title: 'Orders',
        message: e.toString(),
      );
    } finally {
      isLoading.value = false;
    }
  }
}
