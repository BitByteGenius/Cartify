import 'package:cartify/common_widget/widgets/login_singup/loaders/loader.dart';
import 'package:cartify/data/repositories/category_repository.dart';
import 'package:cartify/features/shop/models/category_model.dart';
import 'package:get/get.dart';

class CategoryController extends GetxController {
  static CategoryController get instance => Get.find();

  final isLoading = false.obs;
  final _categoryRepository = Get.put(CategoryRepository());
  RxList<CategoryModel> allCategories = <CategoryModel>[].obs;
  RxList<CategoryModel> featuredCategories = <CategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  /// Load grocery categories from backend API (or removable dummy fallback).
  Future<void> fetchCategories() async {
    try {
      isLoading.value = true;
      final categories = await _categoryRepository.getAllCategories();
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
