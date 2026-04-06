// lib/providers/order_provider.dart
// Manages order state and Razorpay payment flow

import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();

  bool _isLoading = false;
  String? _errorMessage;
  String? _pendingOrderId; // holds order ID during payment

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get pendingOrderId => _pendingOrderId;

  // ─── Create a new order (before payment) ─────────────────────────────────────
  Future<String?> createOrder({
    required ProductModel product,
    required String buyerId,
    required String buyerName,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final order = OrderModel(
        id: '',
        productId: product.id,
        productTitle: product.title,
        productImage: product.imageUrls.isNotEmpty ? product.imageUrls[0] : '',
        price: product.price,
        buyerId: buyerId,
        buyerName: buyerName,
        sellerId: product.sellerId,
        sellerName: product.sellerName,
        status: OrderStatus.pending,
        createdAt: DateTime.now(),
      );

      final orderId = await _orderService.createOrder(order);
      _pendingOrderId = orderId;
      notifyListeners();
      return orderId;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Confirm Payment Success ──────────────────────────────────────────────────
  Future<void> confirmPayment({
    required String orderId,
    required String paymentId,
  }) async {
    try {
      await _orderService.updateOrderStatus(
        orderId: orderId,
        status: OrderStatus.paid,
        paymentId: paymentId,
      );
      _pendingOrderId = null;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ─── Update Order Status (seller side) ───────────────────────────────────────
  Future<bool> updateStatus({
    required String orderId,
    required OrderStatus status,
  }) async {
    try {
      await _orderService.updateOrderStatus(orderId: orderId, status: status);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ─── Stream buyer orders ──────────────────────────────────────────────────────
  Stream<List<OrderModel>> getBuyerOrders(String buyerId) {
    return _orderService.getBuyerOrders(buyerId);
  }

  // ─── Stream seller orders ─────────────────────────────────────────────────────
  Stream<List<OrderModel>> getSellerOrders(String sellerId) {
    return _orderService.getSellerOrders(sellerId);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _clearError() => _errorMessage = null;
}
