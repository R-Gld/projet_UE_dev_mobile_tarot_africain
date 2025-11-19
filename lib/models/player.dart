import 'package:projet_dev_mobile/models/strategy/ai_strategy.dart';

import 'card.dart';

/// Représente un joueur (humain ou robot)
class Player {
  final String name;
  final DifficultyLevel? difficulty; // Null pour les joueurs humains
  final bool isHuman;
  List<Card> hand = [];
  int score;
  int? currentBid; // Annonce pour le tour actuel
  int tricksWon = 0; // Plis gagnés dans le tour actuel

  /// Constructeur
  Player({
    required this.name,
    required this.isHuman,
    this.score = 13, // Score initial (Roi)
    this.difficulty,
  });

  /// Trie la main du joueur
  void sortHand() {
    hand.sort((a, b) {
      // Atouts à la fin
      if (a.isTrump && !b.isTrump) return 1;
      if (!a.isTrump && b.isTrump) return -1;

      // Excuse tout à la fin
      if (a.isFool) return 1;
      if (b.isFool) return -1;

      if (a is TrumpCard && b is TrumpCard) {
        return a.value.compareTo(b.value);
      }

      if (a is OrdinaryCard && b is OrdinaryCard) {
        // Trier par couleur puis par rang décroissant
        if (a.suit != b.suit) {
          return a.suit.index.compareTo(b.suit.index);
        }
        return b.rank.compareTo(a.rank); // Décroissant
      }

      return 0;
    });
  }

  /// Réinitialise pour un nouveau tour
  void resetForRound() {
    hand.clear();
    currentBid = null;
    tricksWon = 0;
  }
}