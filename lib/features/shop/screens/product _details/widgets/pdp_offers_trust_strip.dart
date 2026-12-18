import 'package:cartify/features/shop/models/app_config_model.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// API-driven horizontal Coupon/Combo/Bank offer cards with one-tap Copy Code
/// toast plus a compact Freshness & Trust Promise strip.
class PdpOffersAndTrustSection extends StatelessWidget {
  const PdpOffersAndTrustSection({
    super.key,
    required this.sectionTitle,
    required this.offers,
    required this.trustBadges,
    required this.labels,
  });

  final String sectionTitle;
  final List<ProductOfferModel> offers;
  final List<ProductTrustBadge> trustBadges;
  final PdpUiLabels labels;

  void _copyOfferCode(BuildContext context, ProductOfferModel offer) {
    Clipboard.setData(ClipboardData(text: offer.code));
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${offer.code} ${labels.copiedToastSuffix}'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (offers.isEmpty && trustBadges.isEmpty) {
      return const SizedBox.shrink();
    }
    final tokens = PdpThemeTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (offers.isNotEmpty) ...[
            if (sectionTitle.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Text(
                  sectionTitle,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.heading,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            SizedBox(
              height: 82,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: offers.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final offer = offers[idx];
                  return Container(
                    width: 248,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: offer.accentColor.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: offer.accentColor.withValues(alpha: 0.25),
                        width: 0.9,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  if (offer.badgeText.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1.5,
                                      ),
                                      margin: const EdgeInsets.only(right: 6),
                                      decoration: BoxDecoration(
                                        color: offer.accentColor,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        offer.badgeText,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  Expanded(
                                    child: Text(
                                      offer.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.heading,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                offer.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: tokens.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (offer.code.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          GestureDetector(
                            key: Key('pdp_copy_offer_${offer.id}'),
                            onTap: () => _copyOfferCode(context, offer),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: offer.accentColor.withValues(alpha: 0.4),
                                  width: 0.9,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    offer.code,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: offer.accentColor,
                                    ),
                                  ),
                                  Text(
                                    labels.copyLabel,
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: tokens.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
          if (trustBadges.isNotEmpty) ...[
            if (offers.isNotEmpty) const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: tokens.softSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.hairline, width: 0.8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (final badge in trustBadges.take(4))
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: tokens.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: tokens.hairline,
                                  width: 0.7,
                                ),
                              ),
                              child: Icon(
                                resolveAppIconKey(badge.iconKey),
                                size: 16,
                                color: tokens.emerald,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              badge.label,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: tokens.body,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
