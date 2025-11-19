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
    int foolCount = player.hand.where((c) => c.isFool).length;

    // L'Excuse peut compter comme 0.5 pli (peut gagner ou perdre)
    double estimate = trumpCount * 0.8 + foolCount * 0.5;

    // Si on a des atouts forts (>15), augmenter l'estimation
    int highTrumps = player.hand.where((c) {
      if (c is TrumpCard) return c.value >= 15;
      return false;
    }).length;

    estimate += highTrumps * 0.3;

    int finalBid = estimate.round().clamp(0, cardsInHand);

    // Ajouter un peu d'aléatoire
    finalBid = (finalBid + _random.nextInt(3) - 1).clamp(0, cardsInHand);

    // Vérifier la contrainte de somme
    int sumBids = existingBids.fold(0, (a, b) => a + b);
    if (sumBids + finalBid == totalCards) {
      // Choisir une valeur différente
      if (finalBid > 0) {
        finalBid--;
      } else if (finalBid < cardsInHand) {
        finalBid++;
      }
    }

    return finalBid;
  }

  // Choisit une carte à jouer
  Card chooseCard(Player player, GameState gameState) {
    List<Card> playableCards = List.from(player.hand);

    if (playableCards.isEmpty) {
      return player.hand[0]; // Ne devrait pas arriver
    }

    // Stratégie simple
    if (gameState.currentTrickCards.isEmpty) {
      // Premier à jouer : jouer une carte moyenne
      playableCards.sort(_compareCards);
      int midIndex = playableCards.length ~/ 2;
      return playableCards[midIndex];
    }

    // Essayer de gagner si on n'a pas rempli son contrat
    bool needsToWin = player.currentBid != null && player.tricksWon < player.currentBid!;

    if (needsToWin) {
      // Jouer la plus forte carte
      playableCards.sort((a, b) => _compareCards(b, a));
      return playableCards[0];
    }

    // Sinon jouer la plus faible
    playableCards.sort(_compareCards);
    return playableCards[0];
  }

  // Compare deux cartes (pour le tri)
  int _compareCards(Card a, Card b) {
    if (a is TrumpCard && b is TrumpCard) {
      return a.value.compareTo(b.value);
    }
    if (a is TrumpCard && !b.isTrump) return 1;
    if (!a.isTrump && b is TrumpCard) return -1;
    if (a.isFool) return -1;
    if (b.isFool) return 1;
    return 0;
  }

  // Choisit la valeur de l'Excuse (0 ou 22)
  int chooseExcuseValue(Player player, GameState gameState) {
    // Si on a besoin de gagner des plis
    if (player.currentBid != null && player.tricksWon < player.currentBid!) {
      // Vérifier si on peut gagner avec 22
      Card? currentWinner = _getCurrentWinningCard(gameState);
      if (currentWinner == null) {
        return 22; // Premier à jouer, essayer de gagner
      }

      // Si l'Excuse à 22 peut gagner, la jouer à 22
      if (currentWinner is TrumpCard && currentWinner.value < 22) {
        return 22;
      }

      // Sinon, perdre volontairement
      return 0;
    }

    // Si on a déjà rempli notre contrat, jouer faible
    if (player.currentBid != null && player.tricksWon >= player.currentBid!) {
      return 0;
    }

    // Par défaut, jouer moyen (aléatoire)
    return _random.nextBool() ? 0 : 22;
  }

  // Trouve la carte gagnante actuelle du pli
  Card? _getCurrentWinningCard(GameState gameState) {
    if (gameState.currentTrickCards.isEmpty) return null;

    Card winner = gameState.currentTrickCards[0];
    for (int i = 1; i < gameState.currentTrickCards.length; i++) {
      if (gameState.currentTrickCards[i].compareTo(winner, leadSuit: null) > 0) {
        winner = gameState.currentTrickCards[i];
      }
    }
    return winner;
  }
}