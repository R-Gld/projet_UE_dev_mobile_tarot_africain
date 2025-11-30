import 'package:flutter/material.dart' hide Card;
import '../../models/card.dart';

/// Widget pour afficher une carte de jeu
/// Affiche l'image de la carte avec une ombre et un arrondi des coins
/// A comme attributs:
/// - [card] : la carte à afficher
/// - [width] : la largeur de la carte (la hauteur est calculée automatiquement)
/// - [showBack] : si true, affiche le dos de la carte au lieu de sa face (défaut: false)
class PlayingCardView extends StatelessWidget {
  final Card card;
  final double width;
  final bool showBack;

  const PlayingCardView({
    super.key,
    required this.card,
    this.width = 80,
    this.showBack = false,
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
          showBack ? card.backImagePath : card.imagePath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return _buildCardPlaceholder();
          },
        ),
      ),
    );
  }

  /// Affichage de remplacement si l'image de la carte est introuvable
  Widget _buildCardPlaceholder() {
    return Container(
      color: Colors.grey.shade300,
      child: Center(
        child: Text(
          card.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
