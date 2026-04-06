// lib/screens/products/filter_screen.dart
// Phase 5: Price range and category filter screen

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_helpers.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  RangeValues _priceRange = const RangeValues(0, 100000);
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', ...ProductModel.categories];

  @override
  void initState() {
    super.initState();
    final provider = context.read<ProductProvider>();
    _priceRange = RangeValues(provider.minPrice, provider.maxPrice);
    _selectedCategory = provider.selectedCategory;
  }

  void _applyFilters() {
    context.read<ProductProvider>().applyFilters(
          minPrice: _priceRange.start,
          maxPrice: _priceRange.end,
          category: _selectedCategory,
        );
    Navigator.of(context).pop();
    AppHelpers.showSnackBar(context, 'Filters applied!');
  }

  void _resetFilters() {
    setState(() {
      _priceRange = const RangeValues(0, 100000);
      _selectedCategory = 'All';
    });
    context.read<ProductProvider>().clearSearch();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter Products'),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: const Text('Reset',
                style: TextStyle(color: AppTheme.navy, fontFamily: 'Poppins')),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Price Range ───────────────────────────────────────────────
            const Text(
              'Price Range',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppHelpers.formatPrice(_priceRange.start),
                  style: const TextStyle(
                      color: AppTheme.navy, fontFamily: 'Poppins'),
                ),
                Text(
                  AppHelpers.formatPrice(_priceRange.end),
                  style: const TextStyle(
                      color: AppTheme.navy, fontFamily: 'Poppins'),
                ),
              ],
            ),
            RangeSlider(
              values: _priceRange,
              min: 0,
              max: 100000,
              divisions: 100,
              activeColor: AppTheme.navy,
              inactiveColor: AppTheme.navy.withOpacity(0.2),
              onChanged: (v) => setState(() => _priceRange = v),
            ),
            const SizedBox(height: 24),

            // ── Category ──────────────────────────────────────────────────
            const Text(
              'Category',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.navy
                          : AppTheme.navy.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      cat,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.white : AppTheme.navy,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const Spacer(),

            // ── Apply Button ─────────────────────────────────────────────
            ElevatedButton.icon(
              onPressed: _applyFilters,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Apply Filters'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
