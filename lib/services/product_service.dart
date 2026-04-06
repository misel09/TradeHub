// lib/services/product_service.dart
// Handles all Firestore CRUD for products

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _productsRef =
      FirebaseFirestore.instance.collection('products');

  // ─── Add Product ────────────────────────────────────────────────────────────
  Future<String> addProduct(ProductModel product) async {
    try {
      final docRef = await _productsRef.add(product.toMap());
      return docRef.id;
    } catch (e) {
      throw 'Failed to add product: $e';
    }
  }

  // ─── Update Product ──────────────────────────────────────────────────────────
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _productsRef.doc(product.id).update(product.toMap());
    } catch (e) {
      throw 'Failed to update product: $e';
    }
  }

  // ─── Delete Product ──────────────────────────────────────────────────────────
  Future<void> deleteProduct(String productId) async {
    try {
      await _productsRef.doc(productId).delete();
    } catch (e) {
      throw 'Failed to delete product: $e';
    }
  }

  // ─── Fetch All Products (real-time) ──────────────────────────────────────────
  Stream<List<ProductModel>> getProductsStream() {
    return _productsRef
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ProductModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ─── Fetch Products by Seller ─────────────────────────────────────────────────
  Stream<List<ProductModel>> getSellerProducts(String sellerId) {
    return _productsRef
        .where('sellerId', isEqualTo: sellerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                ProductModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ─── Fetch Products by Category ───────────────────────────────────────────────
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final snapshot = await _productsRef
          .where('category', isEqualTo: category)
          .where('isAvailable', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) =>
              ProductModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw 'Failed to fetch category products: $e';
    }
  }

  // ─── Search Products by Title ─────────────────────────────────────────────────
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      // Firestore does not support full-text search natively.
      // We use range query on lowercase title for basic prefix search.
      final queryLower = query.toLowerCase();
      final snapshot = await _productsRef
          .where('isAvailable', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) =>
              ProductModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .where((p) =>
              p.title.toLowerCase().contains(queryLower) ||
              p.description.toLowerCase().contains(queryLower))
          .toList();
    } catch (e) {
      throw 'Failed to search products: $e';
    }
  }

  // ─── Filter Products by Price Range ──────────────────────────────────────────
  Future<List<ProductModel>> filterByPrice({
    required double minPrice,
    required double maxPrice,
    String? category,
  }) async {
    try {
      Query query = _productsRef
          .where('isAvailable', isEqualTo: true)
          .where('price', isGreaterThanOrEqualTo: minPrice)
          .where('price', isLessThanOrEqualTo: maxPrice);

      if (category != null && category != 'All') {
        query = query.where('category', isEqualTo: category);
      }

      final snapshot = await query.orderBy('price').get();
      return snapshot.docs
          .map((doc) =>
              ProductModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw 'Failed to filter products: $e';
    }
  }

  // ─── Get Single Product ───────────────────────────────────────────────────────
  Future<ProductModel?> getProductById(String productId) async {
    try {
      final doc = await _productsRef.doc(productId).get();
      if (doc.exists) {
        return ProductModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch product: $e';
    }
  }

  // ─── Add Review ───────────────────────────────────────────────────────────────
  Future<void> addReview(ReviewModel review) async {
    try {
      // Save review document
      await _firestore.collection('reviews').add(review.toMap());

      // Update product rating average
      final reviews = await _firestore
          .collection('reviews')
          .where('productId', isEqualTo: review.productId)
          .get();

      final totalRating = reviews.docs
          .fold<double>(0, (sum, doc) => sum + (doc['rating'] as num).toDouble());
      final avgRating = totalRating / reviews.docs.length;

      await _productsRef.doc(review.productId).update({
        'rating': avgRating,
        'ratingCount': reviews.docs.length,
      });

      // Update seller rating
      final sellerReviews = await _firestore
          .collection('reviews')
          .where('sellerId', isEqualTo: review.sellerId)
          .get();

      final sellerTotal = sellerReviews.docs
          .fold<double>(0, (sum, doc) => sum + (doc['rating'] as num).toDouble());
      final sellerAvg = sellerTotal / sellerReviews.docs.length;

      await _firestore.collection('users').doc(review.sellerId).update({
        'rating': sellerAvg,
        'ratingCount': sellerReviews.docs.length,
      });
    } catch (e) {
      throw 'Failed to add review: $e';
    }
  }

  // ─── Seed Sample Data ─────────────────────────────────────────────────────────
  Future<void> seedSampleData(String currentUserId) async {
    final List<Map<String, dynamic>> samples = [
      {
        'title': 'iPhone 15 Pro Max',
        'description': 'Brand new iPhone 15 Pro Max, Titanium Black, 256GB. Sealed box with warranty.',
        'price': 1099.0,
        'category': 'Electronics',
        'imageUrl': 'https://images.unsplash.com/photo-1696446701796-da61225697cc?q=80&w=1000&auto=format&fit=crop',
        'sellerId': currentUserId,
        'sellerName': 'TradeHub Official',
        'sellerPhotoUrl': '',
        'condition': 'New',
        'location': 'New York, NY',
        'isAvailable': true,
        'rating': 4.9,
        'ratingCount': 24,
        'createdAt': DateTime.now().subtract(const Duration(hours: 2)),
      },
      {
        'title': 'MacBook Pro M3 Max',
        'description': '14-inch MacBook Pro with M3 Max chip, 36GB RAM, 1TB SSD. Space Black.',
        'price': 3199.0,
        'category': 'Electronics',
        'imageUrl': 'https://images.unsplash.com/photo-1517336714460-4c501f30af4a?q=80&w=1000&auto=format&fit=crop',
        'sellerId': currentUserId,
        'sellerName': 'TradeHub Official',
        'condition': 'Used - Like New',
        'location': 'San Francisco, CA',
        'isAvailable': true,
        'rating': 5.0,
        'ratingCount': 12,
        'createdAt': DateTime.now().subtract(const Duration(hours: 5)),
      },
      {
        'title': 'Sony A7IV Mirrorless',
        'description': 'Professional full-frame mirrorless camera. 33MP sensor, 4K 60p, barely used.',
        'price': 2499.0,
        'category': 'Photography',
        'imageUrl': 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?q=80&w=1000&auto=format&fit=crop',
        'sellerId': currentUserId,
        'sellerName': 'TradeHub Official',
        'condition': 'Used - Good',
        'location': 'Chicago, IL',
        'isAvailable': true,
        'rating': 4.8,
        'ratingCount': 8,
        'createdAt': DateTime.now().subtract(const Duration(hours: 12)),
      },
      {
        'title': 'Mid-Century Lounge Chair',
        'description': 'Iconic Eames-style lounge chair with ottoman. Premium Italian leather.',
        'price': 850.0,
        'category': 'Furniture',
        'imageUrl': 'https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?q=80&w=1000&auto=format&fit=crop',
        'sellerId': currentUserId,
        'sellerName': 'TradeHub Official',
        'condition': 'New',
        'location': 'Austin, TX',
        'isAvailable': true,
        'rating': 4.7,
        'ratingCount': 15,
        'createdAt': DateTime.now().subtract(const Duration(days: 1)),
      },
      {
        'title': 'Classic Leather Jacket',
        'description': 'Handcrafted genuine leather jacket. Slim fit, vintage brown finish.',
        'price': 199.0,
        'category': 'Fashion',
        'imageUrl': 'https://images.unsplash.com/photo-1521223890158-f9f7c3d5bab3?q=80&w=1000&auto=format&fit=crop',
        'sellerId': currentUserId,
        'sellerName': 'TradeHub Official',
        'condition': 'New',
        'location': 'Portland, OR',
        'isAvailable': true,
        'rating': 4.5,
        'ratingCount': 10,
        'createdAt': DateTime.now().subtract(const Duration(days: 2)),
      },
    ];

    try {
      final batch = _firestore.batch();
      for (var data in samples) {
        final docRef = _productsRef.doc();
        batch.set(docRef, data);
      }
      await batch.commit();
    } catch (e) {
      if (e.toString().contains('permission-denied')) {
        throw 'Firestore Permission Denied. You must set your rules to "Test Mode" in the Firebase Console.';
      }
      throw 'Failed to seed sample data: $e';
    }
  }

  // ─── Get Reviews for Product ──────────────────────────────────────────────────
  Stream<List<ReviewModel>> getProductReviews(String productId) {
    return _firestore
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
            .toList());
  }
}
