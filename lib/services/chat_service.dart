// lib/services/chat_service.dart
// Real-time chat using Firestore

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── Create or Get Chat Room ──────────────────────────────────────────────────
  Future<String> getOrCreateChatRoom({
    required String productId,
    required String productTitle,
    required String productImage,
    required String buyerId,
    required String buyerName,
    required String sellerId,
    required String sellerName,
  }) async {
    // Chat room ID = sorted user IDs + productId for uniqueness
    final participants = [buyerId, sellerId]..sort();
    final chatRoomId = '${participants[0]}_${participants[1]}_$productId';

    final ref = _firestore.collection('chatRooms').doc(chatRoomId);
    final doc = await ref.get();

    if (!doc.exists) {
      // Create new chat room
      final chatRoom = ChatRoom(
        id: chatRoomId,
        productId: productId,
        productTitle: productTitle,
        productImage: productImage,
        buyerId: buyerId,
        buyerName: buyerName,
        sellerId: sellerId,
        sellerName: sellerName,
        lastMessageTime: DateTime.now(),
      );
      await ref.set(chatRoom.toMap());
    }

    return chatRoomId;
  }

  // ─── Send Message ─────────────────────────────────────────────────────────────
  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String senderName,
    required String content,
  }) async {
    try {
      final message = {
        'senderId': senderId,
        'senderName': senderName,
        'content': content,
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
        'type': 'text',
      };

      // Add message to subcollection
      await _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .collection('messages')
          .add(message);

      // Update chat room last message
      await _firestore.collection('chatRooms').doc(chatRoomId).update({
        'lastMessage': content,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw 'Failed to send message: $e';
    }
  }

  // ─── Get Messages Stream ──────────────────────────────────────────────────────
  Stream<List<MessageModel>> getMessages(String chatRoomId) {
    return _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // ─── Get User Chat Rooms ──────────────────────────────────────────────────────
  Stream<List<ChatRoom>> getUserChatRooms(String userId) {
    // Get rooms where user is buyer OR seller
    return _firestore
        .collection('chatRooms')
        .where('buyerId', isEqualTo: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .asyncMap((buyerSnapshot) async {
      final sellerSnapshot = await _firestore
          .collection('chatRooms')
          .where('sellerId', isEqualTo: userId)
          .orderBy('lastMessageTime', descending: true)
          .get();

      final rooms = <ChatRoom>[];
      for (final doc in buyerSnapshot.docs) {
        rooms.add(ChatRoom.fromMap(doc.data(), doc.id));
      }
      for (final doc in sellerSnapshot.docs) {
        rooms.add(ChatRoom.fromMap(doc.data(), doc.id));
      }

      // Sort by latest message
      rooms.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
      return rooms;
    });
  }

  // ─── Mark Messages as Read ────────────────────────────────────────────────────
  Future<void> markAsRead(String chatRoomId) async {
    await _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .update({'unreadCount': 0});
  }
}
