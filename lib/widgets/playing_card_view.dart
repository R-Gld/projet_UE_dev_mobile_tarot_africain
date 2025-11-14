import 'package:flutter/material.dart' hide Card;
import '../models/card.dart';

// Widget pour afficher une carte
class PlayingCardView extends StatelessWidget {
  final Card card;
  final bool showFront;
  final double width;

  const PlayingCardView({
    super.key,
    required this.card,
    this.showFront = true,
    this.width = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width * 1.4,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black, width: 1),
        color: Colors.white,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: showFront
            ? Image.asset(
          card.imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildCardPlaceholder();
          },
        )
            : _buildCardBack(),
      ),
    );
  }

  Widget _buildCardBack() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade800, Colors.red.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.style,
          size: 40,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildCardPlaceholder() {
    String text = '';
    if (card is OrdinaryCard) {
      text = (card as OrdinaryCard).displayName;
    } else if (card is TrumpCard) {
      text = (card as TrumpCard).displayName;
    } else if (card is FoolCard) {
      text = (card as FoolCard).displayName;
    }

    return Container(
      color: Colors.grey.shade300,
      child: Center(
        child: Text(
          text,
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