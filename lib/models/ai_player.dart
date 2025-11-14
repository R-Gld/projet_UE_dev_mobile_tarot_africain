import 'dart:math';
import 'card.dart';
import 'player.dart';
import 'game_state.dart';

// Intelligence artificielle pour les robots
class AIPlayer {
  final Random _random = Random();

  // Fait une annonce réaliste selon la main
  int makeBid(Player player, int cardsInHand, List<int> existingBids, int totalCards) {
    int trumpCount = player.hand.where((c) => c.isTrump).length;
    int highCards = player.hand.where((c) {
      if (c is OrdinaryCard) return c.rank >= 12;
      if (c is TrumpCard) return c.value >= 15;
      return false;
    }).length;

    // Estimation simple : atouts + cartes hautes / 2
    int estimate = ((trumpCount * 1.5 + highCards) / 2).round();
    estimate = estimate.clamp(0, cardsInHand);

    // Ajouter un peu d'aléatoire
    estimate = (estimate + _random.nextInt(3) - 1).clamp(0, cardsInHand);

    // Vérifier la contrainte de somme
    int sumBids = existingBids.fold(0, (a, b) => a + b);
    if (sumBids + estimate == totalCards) {
      // Choisir une valeur différente
      if (estimate > 0) {
        estimate--;
      } else if (estimate < cardsInHand) {
        estimate++;
      }
    }

    return estimate;
  }

  // Choisit une carte à jouer
  Card chooseCard(Player player, GameState gameState) {
    List<Card> playableCards = player.hand.where((card) {
      return gameState.canPlayCard(player, card);
    }).toList();

    if (playableCards.isEmpty) {
      return player.hand[0]; // Ne devrait pas arriver
    }

    // Stratégie simple : jouer la carte la plus faible possible
    if (gameState.currentTrickCards.isEmpty) {
      // Premier à jouer : jouer une carte moyenne
      playableCards.sort((a, b) {
        if (a is TrumpCard && b is TrumpCard) {
          return a.value.compareTo(b.value);
        }
        if (a is OrdinaryCard && b is OrdinaryCard) {
          return a.rank.compareTo(b.rank);
        }
        return 0;
      });

      int midIndex = playableCards.length ~/ 2;
      return playableCards[midIndex];
    }

    // Essayer de gagner si on n'a pas rempli son contrat
    if (player.currentBid != null && player.tricksWon < player.currentBid!) {
      playableCards.sort((a, b) {
        if (a is TrumpCard && b is TrumpCard) {
          return b.value.compareTo(a.value);
        }
        if (a is OrdinaryCard && b is OrdinaryCard) {
          return b.rank.compareTo(a.rank);
        }
        return 0;
      });
      return playableCards[0];
    }

    // Sinon jouer la plus faible
    playableCards.sort((a, b) {
      if (a is TrumpCard && b is TrumpCard) {
        return a.value.compareTo(b.value);
      }
      if (a is OrdinaryCard && b is OrdinaryCard) {
        return a.rank.compareTo(b.rank);
      }
      return 0;
    });

    return playableCards[0];
  }
}