// lib/screens/products/product_detail_screen.dart
// TradeHub Product Detail — Updated for Navy & Cream design

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../utils/app_theme.dart';
import '../chat/chat_screen.dart';
import '../orders/payment_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isOwner = authProvider.currentUser?.uid == product.sellerId;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: MediaQuery.of(context).size.height * 0.45,
                pinned: true,
                backgroundColor: AppTheme.navy,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.navy),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: CachedNetworkImage(
                    imageUrl: product.imageUrls.isNotEmpty ? product.imageUrls[0] : '',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              product.title,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.navy),
                            ),
                          ),
                          Text('\$${product.price}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.maroon)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.category_rounded, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(product.category, style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.navy)),
                      const SizedBox(height: 12),
                      Text(product.description, style: TextStyle(fontSize: 15, color: Colors.grey.shade700, height: 1.6)),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 32,
            left: 20,
            right: 20,
            child: isOwner
                ? const SizedBox()
                : Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          onPressed: () async {
                            final chatProvider = Provider.of<ChatProvider>(context, listen: false);
                            final auth = context.read<AuthProvider>();
                            final roomId = await chatProvider.openChat(
                              productId: product.id,
                              productTitle: product.title,
                              productImage: product.imageUrls.isNotEmpty ? product.imageUrls[0] : '',
                              buyerId: auth.currentUser!.uid,
                              buyerName: auth.currentUser!.name,
                              sellerId: product.sellerId,
                              sellerName: product.sellerName,
                            );
                            if (context.mounted && roomId != null) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    chatRoomId: roomId,
                                    otherUserName: product.sellerName,
                                    productTitle: product.title,
                                  ),
                                ),
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.maroon, width: 2),
                            foregroundColor: AppTheme.maroon,
                            minimumSize: const Size(0, 56),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Icon(Icons.chat_bubble_outline_rounded),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 3,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => PaymentScreen(product: product)),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.navy,
                            minimumSize: const Size(0, 56),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('Buy Now', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
