import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/data/repositories/category_product_repository.dart';
import 'package:cartify/features/shop/controllers/category_controller.dart';
import 'package:cartify/features/shop/screens/category_listing/category_product_listing_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

export 'package:cartify/features/shop/models/home_feed_model.dart';

/// Navigation and cached-image helpers for Home showcase widgets.
/// All storefront catalog data is served dynamically via `HomeFeedRepository`.
class HomeShowcaseData {
  HomeShowcaseData._();

  static void navigateForSectionItem(
    String rawTitle, {
    String? categoryId,
  }) {
    final cleanTitle = rawTitle.replaceAll('\n', ' ').trim();
    final lower = cleanTitle.toLowerCase();

    var resolvedId = categoryId ?? '';
    if (resolvedId.isEmpty && Get.isRegistered<CategoryController>()) {
      final categories = CategoryController.instance.allCategories;
      for (final c in categories) {
        final nameLower = c.name.toLowerCase();
        if (nameLower == lower ||
            lower.contains(nameLower) ||
            nameLower.contains(lower.split(' ').first)) {
          resolvedId = c.id;
          break;
        }
      }
    }

    if (resolvedId.isEmpty) {
      resolvedId =
          MockCategoryProductRepository.normalizeCategoryKey(cleanTitle);
    }

    Get.to(
      () => CategoryProductListingScreen(
        categoryId: resolvedId,
        categoryName: cleanTitle,
      ),
    );
  }
}

class ShowcaseCachedImage extends StatelessWidget {
  const ShowcaseCachedImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.shopping_bag_outlined,
    this.iconColor = const Color(0xFF4B5563),
    this.memCacheWidth = 360,
    this.memCacheHeight,
  });

  final String imageUrl;
  final BoxFit fit;
  final IconData fallbackIcon;
  final Color iconColor;
  final int memCacheWidth;
  final int? memCacheHeight;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty || !imageUrl.startsWith('http')) {
      return Center(
        child: Icon(fallbackIcon, color: iconColor, size: 26),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      fadeInDuration: const Duration(milliseconds: 140),
      placeholder: (_, _) => ColoredBox(
        color: Colors.black.withValues(alpha: 0.03),
      ),
      errorWidget: (_, _, _) => Center(
        child: Icon(fallbackIcon, color: iconColor, size: 24),
      ),
    );
  }
}
