import 'package:cartify/common_widget/widgets/appbar/appbar.dart';
import 'package:cartify/common_widget/widgets/products/ratings/rating_indicator.dart';
import 'package:cartify/common_widget/widgets/shimmers/shimmer_effect.dart';
import 'package:cartify/data/repositories/review_repository.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/models/product_review_model.dart';
import 'package:cartify/features/shop/screens/product_reviews/widgets/rating_progress_indicator.dart';
import 'package:cartify/features/shop/screens/product_reviews/widgets/user_review_card.dart';
import 'package:cartify/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class ProductReviewsScreen extends StatefulWidget {
  const ProductReviewsScreen({
    super.key,
    this.productId = 'default',
    this.repository,
  });

  final String productId;
  final ProductReviewRepository? repository;

  @override
  State<ProductReviewsScreen> createState() => _ProductReviewsScreenState();
}

class _ProductReviewsScreenState extends State<ProductReviewsScreen> {
  late final ProductReviewRepository _repository;
  ProductReviewsSummary? _summary;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProductReviewRepositoryProvider.create();
    final sync = _repository.getCachedSync(widget.productId);
    if (sync != null) {
      _summary = sync;
      _isLoading = false;
    } else {
      _loadReviews();
    }
  }

  Future<void> _loadReviews({bool forceRefresh = false}) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
    });
    try {
      final fetched = await _repository.fetchReviews(
        widget.productId,
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      setState(() {
        _summary = fetched;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = AppConfigController.orRegister.config.value;
    final summary = _summary;

    return Scaffold(
      appBar: TAppBar(
        title: Text(cfg.reviewsTitle),
        showBackArrow: true,
      ),
      body: Builder(
        builder: (context) {
          if (_isLoading && summary == null) {
            return const Padding(
              padding: EdgeInsets.all(TSizes.defaultSpace),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TShimmerEffect(width: double.infinity, height: 110, radius: 14),
                  SizedBox(height: TSizes.spaceBtwSections),
                  TShimmerEffect(width: double.infinity, height: 120, radius: 14),
                  SizedBox(height: TSizes.spaceBtwItems),
                  TShimmerEffect(width: double.infinity, height: 120, radius: 14),
                ],
              ),
            );
          }

          if (_hasError && summary == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(TSizes.defaultSpace),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _errorMessage.isNotEmpty
                          ? _errorMessage
                          : cfg.errorGenericSubtitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: TSizes.spaceBtwItems),
                    ElevatedButton(
                      onPressed: () => _loadReviews(forceRefresh: true),
                      child: Text(cfg.retryLabel),
                    ),
                  ],
                ),
              ),
            );
          }

          if (summary == null || summary.reviews.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(TSizes.defaultSpace),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(cfg.noReviewsText, textAlign: TextAlign.center),
                    const SizedBox(height: TSizes.spaceBtwItems),
                    OutlinedButton(
                      onPressed: () => _loadReviews(forceRefresh: true),
                      child: Text(cfg.refreshLabel),
                    ),
                  ],
                ),
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  TSizes.defaultSpace,
                  TSizes.defaultSpace,
                  TSizes.defaultSpace,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cfg.reviewsSubtitle),
                      const SizedBox(height: TSizes.spaceBtwItems),
                      TOverallProductRating(
                        averageRating: summary.averageRating,
                        breakdown: summary.ratingBreakdown,
                      ),
                      TRtingBarIndicator(rating: summary.averageRating),
                      Text(
                        '${summary.totalReviewsCount}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: TSizes.spaceBtwSections),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: TSizes.defaultSpace,
                ),
                sliver: SliverList.builder(
                  itemCount: summary.reviews.length,
                  itemBuilder: (_, index) =>
                      UserReviewCard(review: summary.reviews[index]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
