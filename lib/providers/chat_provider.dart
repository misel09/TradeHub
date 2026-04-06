// lib/providers/chat_provider.dart
// Manages chat state

import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  bool _isLoading = false;
  String? _errorMessage;
  String? _activeChatRoomId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get activeChatRoomId => _activeChatRoomId;

  // ─── Open or create a chat room ──────────────────────────────────────────────
  Future<String?> openChat({
    required String productId,
    required String productTitle,
    required String productImage,
    required String buyerId,
    required String buyerName,
    required String sellerId,
    required String sellerName,
  }) async {
    _setLoading(true);
    try {
      final roomId = await _chatService.getOrCreateChatRoom(
        productId: productId,
        productTitle: productTitle,
        productImage: productImage,
        buyerId: buyerId,
        buyerName: buyerName,
        sellerId: sellerId,
        sellerName: sellerName,
      );
      _activeChatRoomId = roomId;
      notifyListeners();
      return roomId;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Send a message ───────────────────────────────────────────────────────────
  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String senderName,
    required String content,
  }) async {
    try {
      await _chatService.sendMessage(
        chatRoomId: chatRoomId,
        senderId: senderId,
        senderName: senderName,
        content: content,
      );
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ─── Message stream ───────────────────────────────────────────────────────────
  Stream<List<MessageModel>> getMessages(String chatRoomId) {
    return _chatService.getMessages(chatRoomId);
  }

  // ─── Chat rooms for user ──────────────────────────────────────────────────────
  Stream<List<ChatRoom>> getUserChatRooms(String userId) {
    return _chatService.getUserChatRooms(userId);
  }

  // ─── Mark as read ─────────────────────────────────────────────────────────────
  Future<void> markAsRead(String chatRoomId) async {
    await _chatService.markAsRead(chatRoomId);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
