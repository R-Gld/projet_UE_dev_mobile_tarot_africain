import 'package:flutter/material.dart' hide Card;
import '../models/card.dart';

class PlayingCardView extends StatelessWidget {
  final Card card;
  final double width;

  const PlayingCardView({
    super.key,
    required this.card,
    this.width = 80,
  });

  @override
  Widget build(BuildContext context) {
    final double height = width * 1.4;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(55), // 20% opacity
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          card.imagePath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return _buildCardPlaceholder();
          },
        ),
      ),
    );
  }

  Widget _buildCardPlaceholder() {
    return Container(
      color: Colors.grey.shade300,
      child: Center(
        child: Text(
          card.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
