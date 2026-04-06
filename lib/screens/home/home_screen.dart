// lib/screens/home/home_screen.dart
// TradeHub Home — Redesigned for Navy & Cream aesthetic with Maroon accents

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/product_card.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/search_bar_widget.dart';
import '../../widgets/shimmer_loader.dart';
import '../products/filter_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome_rounded, color: AppTheme.maroon),
            tooltip: 'Seed Sample Data',
            onPressed: () async {
              final auth = Provider.of<AuthProvider>(context, listen: false);
              final productProvider = Provider.of<ProductProvider>(context, listen: false);
              
              final success = await productProvider.seedSampleData(auth.currentUser!.uid);
              if (mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Marketplace seeded with sample products!')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(productProvider.errorMessage ?? 'Seeding failed')),
                  );
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppTheme.navy),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FilterScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async =>
            Provider.of<ProductProvider>(context, listen: false).clearSearch(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar - Simplified Grey Style
              SearchBarWidget(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                onClear: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              ),
              const SizedBox(height: 24),

              // Categories Header
              const Text(
                'Categories',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 16),

              // Horizontal Category List with Circular Icons (Mockup Style)
              SizedBox(
                height: 100, // Increased height for circles and labels
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildCategoryCircle('All', Icons.grid_view_rounded),
                    _buildCategoryCircle('Electronics', Icons.devices_rounded),
                    _buildCategoryCircle('Fashion', Icons.checkroom_rounded),
                    _buildCategoryCircle('Home', Icons.home_repair_service_rounded),
                    _buildCategoryCircle('Sports', Icons.sports_basketball_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Products Header
              const Text(
                'Recent Products',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 16),

              // Product Grid
              Consumer<ProductProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const ShimmerLoader();
                  }

                  final products = provider.products.where((p) {
                    final matchesSearch =
                        p.title.toLowerCase().contains(_searchQuery.toLowerCase());
                    final matchesCategory = _selectedCategory == 'All' ||
                        p.category == _selectedCategory;
                    return matchesSearch && matchesCategory;
                  }).toList();

                  if (products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 48),
                          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          const Text('No products found', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return ProductCard(product: products[index]);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCircle(String category, IconData icon) {
    bool isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = category),
      child: Padding(
        padding: const EdgeInsets.only(right: 20),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.maroon : AppTheme.navy,
                shape: BoxShape.circle,
                boxShadow: isSelected
                    ? [BoxShadow(color: AppTheme.maroon.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]
                    : null,
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              category,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: AppTheme.navy,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
