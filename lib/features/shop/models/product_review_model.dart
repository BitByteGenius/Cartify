import 'package:intl/intl.dart';

/// Immutable domain models for product ratings summary, attribute breakdowns,
/// filter chips, and customer reviews.
class ReviewAttributeScore {
  const ReviewAttributeScore({
    required this.label,
    required this.score,
    this.maxScore = 5.0,
  });

  final String label;
  final double score;
  final double maxScore;

  Map<String, dynamic> toJson() => {
        'label': label,
        'score': score,
        'maxScore': maxScore,
      };

  factory ReviewAttributeScore.fromJson(Map<String, dynamic> json) {
    return ReviewAttributeScore(
      label: (json['label'] ?? '').toString(),
      score: double.tryParse('${json['score'] ?? 0}') ?? 0.0,
      maxScore: double.tryParse('${json['maxScore'] ?? 5}') ?? 5.0,
    );
  }
}

class ReviewFilterChipOption {
  const ReviewFilterChipOption({
    required this.key,
    required this.label,
    this.filterType = 'filter',
  });

  final String key;
  final String label;
  final String filterType;

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'filterType': filterType,
      };

  factory ReviewFilterChipOption.fromJson(Map<String, dynamic> json) {
    return ReviewFilterChipOption(
      key: (json['key'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      filterType: (json['filterType'] ?? 'filter').toString(),
    );
  }
}

class ProductReviewModel {
  const ProductReviewModel({
    required this.id,
    required this.userName,
    required this.avatarUrl,
    required this.rating,
    required this.dateLabel,
    required this.comment,
    this.storeReplyAuthor = '',
    this.storeReplyDate = '',
    this.storeReplyText = '',
    this.verifiedBuyer = false,
    this.boughtVariantLabel = '',
    this.mediaUrls = const [],
    this.helpfulCount = 0,
    this.isHelpfulByMe = false,
  });

  final String id;
  final String userName;
  final String avatarUrl;
  final double rating;
  final String dateLabel;
  final String comment;
  final String storeReplyAuthor;
  final String storeReplyDate;
  final String storeReplyText;
  final bool verifiedBuyer;
  final String boughtVariantLabel;
  final List<String> mediaUrls;
  final int helpfulCount;
  final bool isHelpfulByMe;

  bool get hasStoreReply => storeReplyText.trim().isNotEmpty;

  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  ProductReviewModel copyWith({
    String? id,
    String? userName,
    String? avatarUrl,
    double? rating,
    String? dateLabel,
    String? comment,
    String? storeReplyAuthor,
    String? storeReplyDate,
    String? storeReplyText,
    bool? verifiedBuyer,
    String? boughtVariantLabel,
    List<String>? mediaUrls,
    int? helpfulCount,
    bool? isHelpfulByMe,
  }) {
    return ProductReviewModel(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rating: rating ?? this.rating,
      dateLabel: dateLabel ?? this.dateLabel,
      comment: comment ?? this.comment,
      storeReplyAuthor: storeReplyAuthor ?? this.storeReplyAuthor,
      storeReplyDate: storeReplyDate ?? this.storeReplyDate,
      storeReplyText: storeReplyText ?? this.storeReplyText,
      verifiedBuyer: verifiedBuyer ?? this.verifiedBuyer,
      boughtVariantLabel: boughtVariantLabel ?? this.boughtVariantLabel,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      isHelpfulByMe: isHelpfulByMe ?? this.isHelpfulByMe,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userName': userName,
      'avatarUrl': avatarUrl,
      'rating': rating,
      'dateLabel': dateLabel,
      'comment': comment,
      'storeReplyAuthor': storeReplyAuthor,
      'storeReplyDate': storeReplyDate,
      'storeReplyText': storeReplyText,
      'verifiedBuyer': verifiedBuyer,
      'boughtVariantLabel': boughtVariantLabel,
      'mediaUrls': mediaUrls,
      'helpfulCount': helpfulCount,
      'isHelpfulByMe': isHelpfulByMe,
    };
  }

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    final rawMedia = json['mediaUrls'] as List<dynamic>? ?? const [];
    return ProductReviewModel(
      id: (json['id'] ?? '').toString(),
      userName: (json['userName'] ?? json['author'] ?? '').toString(),
      avatarUrl: (json['avatarUrl'] ?? '').toString(),
      rating: double.tryParse('${json['rating'] ?? 0}') ?? 0.0,
      dateLabel: (json['dateLabel'] ?? json['createdAtLabel'] ?? '').toString(),
      comment: (json['comment'] ?? '').toString(),
      storeReplyAuthor: (json['storeReplyAuthor'] ?? '').toString(),
      storeReplyDate: (json['storeReplyDate'] ?? '').toString(),
      storeReplyText: (json['storeReplyText'] ?? '').toString(),
      verifiedBuyer: json['verifiedBuyer'] == true,
      boughtVariantLabel: (json['boughtVariantLabel'] ?? '').toString(),
      mediaUrls: rawMedia.map((e) => e.toString()).toList(),
      helpfulCount: int.tryParse('${json['helpfulCount'] ?? 0}') ?? 0,
      isHelpfulByMe: json['isHelpfulByMe'] == true,
    );
  }
}

class ProductReviewsSummary {
  const ProductReviewsSummary({
    required this.averageRating,
    required this.totalReviewsCount,
    required this.ratingBreakdown,
    required this.reviews,
    this.totalRatings = 0,
    this.attributeScores = const [],
    this.filterChips = const [],
    this.hasMore = false,
  });

  final double averageRating;
  final int totalReviewsCount;
  final int totalRatings;
  final Map<int, double> ratingBreakdown;
  final List<ProductReviewModel> reviews;
  final List<ReviewAttributeScore> attributeScores;
  final List<ReviewFilterChipOption> filterChips;
  final bool hasMore;

  static final NumberFormat _ratingsFormatter = NumberFormat.decimalPattern();

  int get resolvedTotalRatings =>
      totalRatings > 0 ? totalRatings : totalReviewsCount;

  String get formattedTotalRatings =>
      _ratingsFormatter.format(resolvedTotalRatings);

  static const ProductReviewsSummary empty = ProductReviewsSummary(
    averageRating: 0.0,
    totalReviewsCount: 0,
    ratingBreakdown: {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
    reviews: [],
    totalRatings: 0,
    attributeScores: [],
    filterChips: [],
    hasMore: false,
  );

  ProductReviewsSummary copyWith({
    double? averageRating,
    int? totalReviewsCount,
    int? totalRatings,
    Map<int, double>? ratingBreakdown,
    List<ProductReviewModel>? reviews,
    List<ReviewAttributeScore>? attributeScores,
    List<ReviewFilterChipOption>? filterChips,
    bool? hasMore,
  }) {
    return ProductReviewsSummary(
      averageRating: averageRating ?? this.averageRating,
      totalReviewsCount: totalReviewsCount ?? this.totalReviewsCount,
      totalRatings: totalRatings ?? this.totalRatings,
      ratingBreakdown: ratingBreakdown ?? this.ratingBreakdown,
      reviews: reviews ?? this.reviews,
      attributeScores: attributeScores ?? this.attributeScores,
      filterChips: filterChips ?? this.filterChips,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'averageRating': averageRating,
      'totalReviewsCount': totalReviewsCount,
      'totalRatings': totalRatings,
      'ratingBreakdown': {
        for (final entry in ratingBreakdown.entries)
          entry.key.toString(): entry.value,
      },
      'reviews': reviews.map((r) => r.toJson()).toList(),
      'attributeScores': attributeScores.map((e) => e.toJson()).toList(),
      'filterChips': filterChips.map((e) => e.toJson()).toList(),
      'hasMore': hasMore,
    };
  }

  factory ProductReviewsSummary.fromJson(Map<String, dynamic> json) {
    final rawBreakdown =
        json['ratingBreakdown'] ?? json['distribution'] ?? const {};
    final breakdown = <int, double>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    if (rawBreakdown is Map) {
      double maxVal = 0;
      final parsed = <int, double>{};
      for (final entry in rawBreakdown.entries) {
        final star = int.tryParse(entry.key.toString());
        final val = double.tryParse(entry.value.toString());
        if (star != null && val != null) {
          parsed[star] = val;
          if (val > maxVal) maxVal = val;
        }
      }
      final normalizeBy = maxVal > 1.0 ? maxVal : 1.0;
      for (final entry in parsed.entries) {
        breakdown[entry.key] = (entry.value / normalizeBy).clamp(0.0, 1.0);
      }
    }

    final rawReviews = json['reviews'] as List<dynamic>? ?? const [];
    final rawAttrs = json['attributeScores'] as List<dynamic>? ?? const [];
    final rawChips = json['filterChips'] as List<dynamic>? ?? const [];

    return ProductReviewsSummary(
      averageRating: double.tryParse('${json['averageRating'] ?? 0}') ?? 0.0,
      totalReviewsCount:
          int.tryParse('${json['totalReviewsCount'] ?? json['totalReviews'] ?? 0}') ??
              0,
      totalRatings: int.tryParse('${json['totalRatings'] ?? 0}') ?? 0,
      ratingBreakdown: breakdown,
      reviews: rawReviews
          .whereType<Map>()
          .map((e) => ProductReviewModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      attributeScores: rawAttrs
          .whereType<Map>()
          .map(
            (e) => ReviewAttributeScore.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      filterChips: rawChips
          .whereType<Map>()
          .map(
            (e) =>
                ReviewFilterChipOption.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      hasMore: json['hasMore'] == true,
    );
  }
}
