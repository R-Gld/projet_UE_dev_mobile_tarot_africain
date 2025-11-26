import 'strategy/ai_strategy.dart';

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
  /// Prends en paramètre:
  /// - [name] le nom du joueur
  /// - [isHuman] booléen indiquant si le joueur est humain
  /// - [score] le score initial (par défaut 13 pour le Roi)
  /// - [difficulty] la difficulté de l'IA (null pour les humains)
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
