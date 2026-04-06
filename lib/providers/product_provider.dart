// lib/providers/product_provider.dart
// Manages product state (listing, search, filter, add)

import 'dart:io';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../services/product_service.dart';
import '../services/storage_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();
  final StorageService _storageService = StorageService();

  List<ProductModel> _products = [];
  List<ProductModel> _searchResults = [];
  bool _isLoading = false;
  bool _isUploading = false;
  String? _errorMessage;
  String _selectedCategory = 'All';
  double _minPrice = 0;
  double _maxPrice = 100000;

  // ─── Getters ──────────────────────────────────────────────────────────────────
  List<ProductModel> get products => _products;
  List<ProductModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  double get minPrice => _minPrice;
  double get maxPrice => _maxPrice;

  // ─── Load All Products (streamed) ─────────────────────────────────────────────
  Stream<List<ProductModel>> getProductsStream() {
    return _productService.getProductsStream();
  }

  Stream<List<ProductModel>> getSellerProductsStream(String sellerId) {
    return _productService.getSellerProducts(sellerId);
  }

  // ─── Add New Product with Image Upload ───────────────────────────────────────
  Future<bool> addProduct({
    required String sellerId,
    required String sellerName,
    required String sellerPhotoUrl,
    required String title,
    required String description,
    required double price,
    required String category,
    required List<File> imageFiles,
  }) async {
    _setUploading(true);
    _clearError();
    try {
      // 1. Upload images to Firebase Storage
      final imageUrls = await _storageService.uploadMultipleImages(
        imageFiles: imageFiles,
        sellerId: sellerId,
      );

      // 2. Create product model
      final product = ProductModel(
        id: '',
        sellerId: sellerId,
        sellerName: sellerName,
        sellerPhotoUrl: sellerPhotoUrl,
        title: title,
        description: description,
        price: price,
        category: category,
        imageUrls: imageUrls,
        createdAt: DateTime.now(),
      );

      // 3. Save to Firestore
      await _productService.addProduct(product);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setUploading(false);
    }
  }

  // ─── Search ───────────────────────────────────────────────────────────────────
  Future<void> searchProducts(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _setLoading(true);
    try {
      _searchResults = await _productService.searchProducts(query);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // ─── Filter ────────────────────────────────────────────────────────────────────
  Future<void> applyFilters({
    required double minPrice,
    required double maxPrice,
    String? category,
  }) async {
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _selectedCategory = category ?? 'All';
    _setLoading(true);
    try {
      _searchResults = await _productService.filterByPrice(
        minPrice: minPrice,
        maxPrice: maxPrice,
        category: category == 'All' ? null : category,
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // ─── Add Review ───────────────────────────────────────────────────────────────
  Future<bool> addReview(ReviewModel review) async {
    try {
      await _productService.addReview(review);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Stream<List<ReviewModel>> getProductReviews(String productId) {
    return _productService.getProductReviews(productId);
  }

  // ─── Delete Product ───────────────────────────────────────────────────────────
  Future<bool> deleteProduct(String productId) async {
    try {
      await _productService.deleteProduct(productId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ─── Seed Sample Data ─────────────────────────────────────────────────────────
  Future<bool> seedSampleData(String userId) async {
    _setLoading(true);
    _clearError();
    try {
      await _productService.seedSampleData(userId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────────
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setUploading(bool value) {
    _isUploading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }
}
