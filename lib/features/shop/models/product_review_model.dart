/// Immutable domain models for product ratings breakdown and user reviews.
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

  bool get hasStoreReply => storeReplyText.trim().isNotEmpty;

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
    };
  }

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    return ProductReviewModel(
      id: (json['id'] ?? '').toString(),
      userName: (json['userName'] ?? '').toString(),
      avatarUrl: (json['avatarUrl'] ?? '').toString(),
      rating: double.tryParse('${json['rating'] ?? 0}') ?? 0.0,
      dateLabel: (json['dateLabel'] ?? '').toString(),
      comment: (json['comment'] ?? '').toString(),
      storeReplyAuthor: (json['storeReplyAuthor'] ?? '').toString(),
      storeReplyDate: (json['storeReplyDate'] ?? '').toString(),
      storeReplyText: (json['storeReplyText'] ?? '').toString(),
    );
  }
}

class ProductReviewsSummary {
  const ProductReviewsSummary({
    required this.averageRating,
    required this.totalReviewsCount,
    required this.ratingBreakdown,
    required this.reviews,
  });

  final double averageRating;
  final int totalReviewsCount;
  final Map<int, double> ratingBreakdown;
  final List<ProductReviewModel> reviews;

  static const ProductReviewsSummary empty = ProductReviewsSummary(
    averageRating: 0.0,
    totalReviewsCount: 0,
    ratingBreakdown: {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
    reviews: [],
  );

  ProductReviewsSummary copyWith({
    double? averageRating,
    int? totalReviewsCount,
    Map<int, double>? ratingBreakdown,
    List<ProductReviewModel>? reviews,
  }) {
    return ProductReviewsSummary(
      averageRating: averageRating ?? this.averageRating,
      totalReviewsCount: totalReviewsCount ?? this.totalReviewsCount,
      ratingBreakdown: ratingBreakdown ?? this.ratingBreakdown,
      reviews: reviews ?? this.reviews,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'averageRating': averageRating,
      'totalReviewsCount': totalReviewsCount,
      'ratingBreakdown': {
        for (final entry in ratingBreakdown.entries)
          entry.key.toString(): entry.value,
      },
      'reviews': reviews.map((r) => r.toJson()).toList(),
    };
  }

  factory ProductReviewsSummary.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['ratingBreakdown'];
    final breakdown = <int, double>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    if (rawBreakdown is Map) {
      for (final entry in rawBreakdown.entries) {
        final star = int.tryParse(entry.key.toString());
        final ratio = double.tryParse(entry.value.toString());
        if (star != null && ratio != null) {
          breakdown[star] = ratio.clamp(0.0, 1.0);
        }
      }
    }

    final rawReviews = json['reviews'] as List<dynamic>? ?? const [];
    return ProductReviewsSummary(
      averageRating: double.tryParse('${json['averageRating'] ?? 0}') ?? 0.0,
      totalReviewsCount:
          int.tryParse('${json['totalReviewsCount'] ?? 0}') ?? 0,
      ratingBreakdown: breakdown,
      reviews: rawReviews
          .whereType<Map>()
          .map((e) => ProductReviewModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
