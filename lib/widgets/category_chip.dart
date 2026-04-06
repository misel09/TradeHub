// lib/widgets/category_chip.dart
// Animated category filter chip

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.navy
              : AppTheme.navy.withOpacity(0.06),
          borderRadius: isSelected ? BorderRadius.circular(20) : BorderRadius.circular(14),
          border: isSelected ? null : Border.all(color: AppTheme.navy.withOpacity(0.15), width: 1),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.navy.withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? Colors.white : AppTheme.navy,
          ),
        ),
      ),
    );
  }
}
