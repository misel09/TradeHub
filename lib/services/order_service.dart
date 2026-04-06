// lib/services/order_service.dart
// Manages orders in Firestore

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _ordersRef =
      FirebaseFirestore.instance.collection('orders');

  // ─── Create Order ─────────────────────────────────────────────────────────────
  Future<String> createOrder(OrderModel order) async {
    try {
      final docRef = await _ordersRef.add(order.toMap());
      return docRef.id;
    } catch (e) {
      throw 'Failed to create order: $e';
    }
  }

  // ─── Update Order Status ──────────────────────────────────────────────────────
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus status,
    String? paymentId,
  }) async {
    try {
      final updates = <String, dynamic>{
        'status': status.name,
        'updatedAt': DateTime.now(),
      };
      if (paymentId != null) updates['paymentId'] = paymentId;

      await _ordersRef.doc(orderId).update(updates);
    } catch (e) {
      throw 'Failed to update order status: $e';
    }
  }

  // ─── Get Buyer Orders ─────────────────────────────────────────────────────────
  Stream<List<OrderModel>> getBuyerOrders(String buyerId) {
    return _ordersRef
        .where('buyerId', isEqualTo: buyerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ─── Get Seller Orders ────────────────────────────────────────────────────────
  Stream<List<OrderModel>> getSellerOrders(String sellerId) {
    return _ordersRef
        .where('sellerId', isEqualTo: sellerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // ─── Get Single Order ─────────────────────────────────────────────────────────
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final doc = await _ordersRef.doc(orderId).get();
      if (doc.exists) {
        return OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch order: $e';
    }
  }
}
