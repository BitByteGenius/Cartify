import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/models/product_review_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:readmore/readmore.dart';

/// Complete interactive Ratings & Reviews section anchored via [GlobalKey],
/// featuring animated distribution bars, attribute scores, filter/sort chips,
/// photo lightbox thumbnails, helpful vote toggle, and Write a Review sheet.
class PdpReviewsSection extends StatelessWidget {
  const PdpReviewsSection({
    super.key,
    required this.sectionTitle,
    required this.summary,
    required this.labels,
    required this.isLoading,
    required this.activeFilter,
    required this.activeSort,
    required this.selectedStar,
    required this.isSubmitting,
    required this.onSelectChip,
    required this.onToggleHelpful,
    required this.onSubmitReview,
  });

  final String sectionTitle;
  final ProductReviewsSummary summary;
  final PdpUiLabels labels;
  final bool isLoading;
  final String activeFilter;
  final String activeSort;
  final int? selectedStar;
  final bool isSubmitting;
  final ValueChanged<ReviewFilterChipOption> onSelectChip;
  final ValueChanged<ProductReviewModel> onToggleHelpful;
  final Future<bool> Function({
    required double rating,
    required String comment,
    List<String> mediaPaths,
  }) onSubmitReview;

  void _openWriteReviewSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WriteReviewSheet(
        labels: labels,
        isSubmitting: isSubmitting,
        onSubmit: onSubmitReview,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                sectionTitle,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.heading,
                  letterSpacing: -0.25,
                ),
              ),
              OutlinedButton.icon(
                key: const Key('pdp_write_review_btn'),
                onPressed: () => _openWriteReviewSheet(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: tokens.emerald,
                  side: BorderSide(color: tokens.emerald, width: 1.0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.rate_review_outlined, size: 15),
                label: Text(
                  labels.writeReviewLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Overview Card: Score + Distribution Bars + Attribute Scores
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.softSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: tokens.hairline, width: 0.8),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              summary.averageRating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                color: tokens.heading,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.star_rounded,
                              size: 22,
                              color: tokens.starAmber,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${summary.formattedTotalRatings} ${labels.ratingsSuffix}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: tokens.muted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: RepaintBoundary(
                        child: Column(
                          children: [
                            for (var star = 5; star >= 1; star--)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 14,
                                      child: Text(
                                        '$star',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: tokens.body,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: (summary.ratingBreakdown[star] ??
                                                  0.0)
                                              .clamp(0.0, 1.0),
                                          minHeight: 6,
                                          backgroundColor: tokens.hairline,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            star >= 4
                                                ? tokens.emerald
                                                : star == 3
                                                    ? tokens.starAmber
                                                    : tokens.badgeCoralText,
                                          ),
                                        ),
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
                ),
                if (summary.attributeScores.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Divider(height: 1, thickness: 0.6, color: tokens.hairline),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final attr in summary.attributeScores)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: tokens.hairline, width: 0.7),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                attr.label,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: tokens.body,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${attr.score.toStringAsFixed(1)}★',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: tokens.emerald,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Filter & Sort Chips
          if (summary.filterChips.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: summary.filterChips.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final chip = summary.filterChips[idx];
                  final selected = (chip.filterType == 'sort' &&
                          activeSort == chip.key) ||
                      (chip.filterType == 'rating' &&
                          selectedStar ==
                              int.tryParse(chip.key.replaceAll('star_', ''))) ||
                      (chip.filterType == 'filter' && activeFilter == chip.key);
                  return GestureDetector(
                    key: Key('pdp_review_chip_${chip.key}'),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelectChip(chip);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? tokens.emeraldSoft : tokens.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected ? tokens.emerald : tokens.hairline,
                          width: selected ? 1.2 : 0.9,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          chip.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected ? tokens.emerald : tokens.body,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 12),

          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (summary.reviews.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tokens.softSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tokens.hairline, width: 0.7),
              ),
              child: Column(
                children: [
                  Text(
                    labels.noReviewsYetLabel,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: tokens.heading,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    labels.noReviewsInviteLabel,
                    style: TextStyle(fontSize: 12, color: tokens.muted),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < summary.reviews.length; i++) ...[
                  if (i > 0)
                    Divider(height: 20, thickness: 0.6, color: tokens.hairline),
                  _PdpReviewCard(
                    review: summary.reviews[i],
                    labels: labels,
                    onToggleHelpful: () => onToggleHelpful(summary.reviews[i]),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _PdpReviewCard extends StatelessWidget {
  const _PdpReviewCard({
    required this.review,
    required this.labels,
    required this.onToggleHelpful,
  });

  final ProductReviewModel review;
  final PdpUiLabels labels;
  final VoidCallback onToggleHelpful;

  void _openPhotoViewer(BuildContext context, String imageUrl) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              child: imageUrl.startsWith('http')
                  ? CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.contain)
                  : Image.file(File(imageUrl), fit: BoxFit.contain),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: tokens.emeraldSoft,
              backgroundImage: review.avatarUrl.startsWith('http')
                  ? CachedNetworkImageProvider(review.avatarUrl)
                  : null,
              child: review.avatarUrl.isEmpty
                  ? Text(
                      review.initials,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: tokens.emerald,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          review.userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.heading,
                          ),
                        ),
                      ),
                      if (review.verifiedBuyer) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.emeraldSoft,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: 11,
                                color: tokens.emerald,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                labels.verifiedBuyerLabel,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: tokens.emerald,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    [
                      review.dateLabel,
                      if (review.boughtVariantLabel.isNotEmpty)
                        '${labels.boughtPrefix}${review.boughtVariantLabel}',
                    ].where((s) => s.isNotEmpty).join(' • '),
                    style: TextStyle(fontSize: 11, color: tokens.muted),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: tokens.emerald,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    review.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.star_rounded, size: 11, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ReadMoreText(
          review.comment,
          trimLines: 3,
          trimMode: TrimMode.Line,
          trimCollapsedText: ' ...more',
          trimExpandedText: ' less',
          style: TextStyle(fontSize: 13, color: tokens.body, height: 1.4),
          moreStyle: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: tokens.emerald,
          ),
          lessStyle: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: tokens.emerald,
          ),
        ),
        if (review.mediaUrls.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: review.mediaUrls.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final url = review.mediaUrls[idx];
                return GestureDetector(
                  onTap: () => _openPhotoViewer(context, url),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 58,
                      height: 58,
                      child: url.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: url,
                              fit: BoxFit.cover,
                              memCacheWidth: 140,
                              memCacheHeight: 140,
                              fadeInDuration: Duration.zero,
                            )
                          : Image.file(File(url), fit: BoxFit.cover),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 8),
        GestureDetector(
          key: Key('pdp_review_helpful_${review.id}'),
          onTap: () {
            HapticFeedback.selectionClick();
            onToggleHelpful();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: review.isHelpfulByMe
                  ? tokens.emeraldSoft
                  : tokens.softSurface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: review.isHelpfulByMe ? tokens.emerald : tokens.hairline,
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  review.isHelpfulByMe
                      ? Icons.thumb_up_alt_rounded
                      : Icons.thumb_up_off_alt_rounded,
                  size: 13,
                  color: review.isHelpfulByMe ? tokens.emerald : tokens.muted,
                ),
                const SizedBox(width: 5),
                Text(
                  '${labels.helpfulLabel} (${review.helpfulCount})',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: review.isHelpfulByMe ? tokens.emerald : tokens.body,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WriteReviewSheet extends StatefulWidget {
  const _WriteReviewSheet({
    required this.labels,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final PdpUiLabels labels;
  final bool isSubmitting;
  final Future<bool> Function({
    required double rating,
    required String comment,
    List<String> mediaPaths,
  }) onSubmit;

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  final TextEditingController _commentController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final List<String> _pickedPaths = [];
  double _rating = 5.0;
  bool _submitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1024,
      );
      if (file != null && mounted) {
        setState(() => _pickedPaths.add(file.path));
      }
    } catch (_) {}
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    setState(() => _submitting = true);
    final ok = await widget.onSubmit(
      rating: _rating,
      comment: _commentController.text,
      mediaPaths: _pickedPaths.toList(growable: false),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.labels.writeReviewLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: tokens.heading,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.labels.rateProductLabel,
                  style: TextStyle(fontSize: 12.5, color: tokens.muted),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var star = 1; star <= 5; star++)
                      IconButton(
                        key: Key('pdp_rate_star_$star'),
                        onPressed: () =>
                            setState(() => _rating = star.toDouble()),
                        icon: Icon(
                          star <= _rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: tokens.starAmber,
                          size: 32,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const Key('pdp_review_comment_input'),
                  controller: _commentController,
                  maxLines: 3,
                  validator: (val) =>
                      (val == null || val.trim().length < 4)
                          ? widget.labels.reviewHintLabel
                          : null,
                  decoration: InputDecoration(
                    hintText: widget.labels.reviewHintLabel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                      label: Text(widget.labels.addPhotoLabel),
                    ),
                    const SizedBox(width: 8),
                    if (_pickedPaths.isNotEmpty)
                      Text(
                        '${_pickedPaths.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: tokens.emerald,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    key: const Key('pdp_submit_review_btn'),
                    onPressed: _submitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tokens.emerald,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            widget.labels.submitReviewLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
