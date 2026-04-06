// lib/widgets/rating_bar_widget.dart
// Interactive star rating slider used in review form

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../utils/app_theme.dart';

class RatingBarWidget extends StatelessWidget {
  final ValueChanged<double> onRatingUpdate;
  final double initialRating;

  const RatingBarWidget({
    super.key,
    required this.onRatingUpdate,
    this.initialRating = 5.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Rating',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        RatingBar.builder(
          initialRating: initialRating,
          minRating: 1,
          direction: Axis.horizontal,
          allowHalfRating: true,
          itemCount: 5,
          itemSize: 32,
          itemPadding: const EdgeInsets.symmetric(horizontal: 2),
          itemBuilder: (_, __) => const Icon(
            Icons.star_rounded,
            color: Colors.amber,
          ),
          onRatingUpdate: onRatingUpdate,
          glowColor: Colors.amber.withOpacity(0.3),
          glow: true,
        ),
      ],
    );
  }
}
