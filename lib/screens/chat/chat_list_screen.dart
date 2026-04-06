// lib/screens/chat/chat_list_screen.dart
// TradeHub Chat List — Redesigned for Navy & Cream aesthetic

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../models/message_model.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Messages'),
        centerTitle: false,
      ),
      body: StreamBuilder<List<ChatRoom>>(
        stream: chatProvider.getUserChatRooms(auth.currentUser!.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.navy));
          }

          final rooms = snapshot.data ?? [];

          if (rooms.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline_rounded, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('No messages yet', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rooms.length,
            separatorBuilder: (context, index) => const Divider(color: Color(0xFFEEEEEE), height: 32),
            itemBuilder: (context, index) {
              final room = rooms[index];
              final isBuyer = room.buyerId == auth.currentUser!.uid;
              final otherUserName = isBuyer ? room.sellerName : room.buyerName;

              return ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      chatRoomId: room.id,
                      otherUserName: otherUserName,
                      productTitle: room.productTitle,
                    ),
                  ),
                ),
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.softGrey,
                  child: const Icon(Icons.person_rounded, color: AppTheme.navy, size: 30),
                ),
                title: Text(
                  otherUserName,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.navy),
                ),
                subtitle: Text(
                  room.lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 18),
              );
            },
          );
        },
      ),
    );
  }
}
