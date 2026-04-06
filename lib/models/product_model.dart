// lib/models/product_model.dart
class ProductModel {
  final String id;
  final String sellerId;
  final String sellerName;
  final String sellerPhotoUrl;
  final String title;
  final String description;
  final double price;
  final String category;
  final List<String> imageUrls;
  final double rating;
  final int ratingCount;
  final bool isAvailable;
  final DateTime createdAt;

  static const List<String> categories = [
    'Electronics',
    'Clothing',
    'Books',
    'Furniture',
    'Vehicles',
    'Sports',
    'Toys',
    'Other',
  ];

  ProductModel({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    this.sellerPhotoUrl = '',
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrls,
    this.rating = 0.0,
    this.ratingCount = 0,
    this.isAvailable = true,
    required this.createdAt,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map, String docId) {
    return ProductModel(
      id: docId,
      sellerId: map['sellerId'] ?? '',
      sellerName: map['sellerName'] ?? '',
      sellerPhotoUrl: map['sellerPhotoUrl'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      category: map['category'] ?? 'Other',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      rating: (map['rating'] ?? 0.0).toDouble(),
      ratingCount: map['ratingCount'] ?? 0,
      isAvailable: map['isAvailable'] ?? true,
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerPhotoUrl': sellerPhotoUrl,
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'imageUrls': imageUrls,
      'rating': rating,
      'ratingCount': ratingCount,
      'isAvailable': isAvailable,
      'createdAt': createdAt,
    };
  }

  ProductModel copyWith({
    String? title,
    String? description,
    double? price,
    String? category,
    List<String>? imageUrls,
    double? rating,
    int? ratingCount,
    bool? isAvailable,
  }) {
    return ProductModel(
      id: id,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerPhotoUrl: sellerPhotoUrl,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrls: imageUrls ?? this.imageUrls,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt,
    );
  }
}
