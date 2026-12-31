import 'package:cartify/features/personalization/controllers/account_hub_controller.dart';
import 'package:flutter/widgets.dart';

enum ImageVariant { thumb, card, hero }

/// Resolves sized WebP variant URLs (matching backend `-thumb.webp`, `-card.webp`,
/// `-hero.webp` naming) and computes DPR-aware `memCacheWidth` / `memCacheHeight`
/// while respecting the customer's `Image Quality / Data Saver` preference.
class ImageVariantHelper {
  ImageVariantHelper._();

  static final RegExp _variantSuffixRe =
      RegExp(r'-(thumb|card|hero)\.webp$', caseSensitive: false);

  /// Computes a bounded memory-cache pixel dimension from logical DP size and
  /// device pixel ratio, scaled by the user's Data Saver preference.
  static int memCachePx(
    BuildContext context,
    double logicalSize, {
    int minPx = 48,
    int maxPx = 1280,
  }) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final rawPx = (logicalSize * dpr).round();
    final scaled = AccountHubController.currentImageQuality.scaleCachePx(rawPx);
    return scaled.clamp(minPx, maxPx);
  }

  /// Rewrites a Cartify variant URL (e.g. `.../abc-card.webp`) to the requested
  /// variant, automatically stepping down to `thumb` on low-data mode for cards.
  static String resolveUrl(
    String url, {
    ImageVariant variant = ImageVariant.card,
  }) {
    final clean = url.trim();
    if (clean.isEmpty) return clean;
    if (!_variantSuffixRe.hasMatch(clean)) return clean;

    final effectiveVariant = variant == ImageVariant.hero
        ? AccountHubController.currentImageQuality.name == 'low'
            ? ImageVariant.card
            : ImageVariant.hero
        : variant;

    return clean.replaceFirst(
      _variantSuffixRe,
      '-${effectiveVariant.name}.webp',
    );
  }
}
