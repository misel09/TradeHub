// lib/models/review_model.dart
class ReviewModel {
  final String id;
  final String productId;
  final String sellerId;
  final String reviewerId;
  final String reviewerName;
  final String reviewerPhoto;
  final double rating; 
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.productId,
    required this.sellerId,
    required this.reviewerId,
    required this.reviewerName,
    this.reviewerPhoto = '',
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map, String docId) {
    return ReviewModel(
      id: docId,
      productId: map['productId'] ?? '',
      sellerId: map['sellerId'] ?? '',
      reviewerId: map['reviewerId'] ?? '',
      reviewerName: map['reviewerName'] ?? '',
      reviewerPhoto: map['reviewerPhoto'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      comment: map['comment'] ?? '',
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'sellerId': sellerId,
      'reviewerId': reviewerId,
      'reviewerName': reviewerName,
      'reviewerPhoto': reviewerPhoto,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }
}
