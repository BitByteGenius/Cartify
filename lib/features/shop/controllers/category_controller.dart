import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/category_repository.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:get/get.dart';

class CategoryController extends GetxController {
  static CategoryController get instance => Get.find();

  final isLoading = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final _categoryRepository = Get.put(CategoryRepository());
  RxList<CategoryModel> allCategories = <CategoryModel>[].obs;
  RxList<CategoryModel> featuredCategories = <CategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  /// Load grocery categories from [CategoryRepository].
  Future<void> fetchCategories({bool forceRefresh = false}) async {
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';
      final categories =
          await _categoryRepository.getAllCategories(forceRefresh: forceRefresh);
      allCategories.assignAll(categories);

      featuredCategories.assignAll(
        allCategories
            .where(
              (category) =>
                  category.isFeatured &&
                  (category.parentId == null || category.parentId!.isEmpty),
            )
            .take(8)
            .toList(),
      );
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
      TLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Subcategories belonging to [parentId].
  List<CategoryModel> getSubCategories(String parentId) {
    return allCategories.where((cat) => cat.parentId == parentId).toList();
  }
}
