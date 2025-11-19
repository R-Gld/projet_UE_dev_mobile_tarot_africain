import 'ai_strategy.dart';
import '../card.dart';
import '../player.dart';
import '../game_state.dart';

class EasyStrategy extends AIStrategy {
  @override
  int makeBid(Player player, int cardsInHand, List<int> existingBids, int totalCards, GameState gameState) {
    // Compte les atouts en main.
    int trumpCount = player.hand.where((c) => c.isTrump).length;

    // Estimation très simple : environ 60% des atouts → plis potentiels.
    int estimate = (trumpCount * 0.6).round();

    // Ajoute un léger bruit aléatoire pour rendre l’IA imprévisible.
    estimate = (estimate + random.nextInt(3) - 1).clamp(0, cardsInHand);

    // Évite de faire atteindre le total des annonces.
    int sumBids = existingBids.fold(0, (a, b) => a + b);
    if (sumBids + estimate == totalCards) {
      estimate = (estimate > 0) ? estimate - 1 : estimate + 1;
    }

    return estimate.clamp(0, cardsInHand);
  }

  @override
  Card chooseCard(Player player, GameState gameState) {
    // Copie la main.
    List<Card> hand = List.from(player.hand);
    if (hand.isEmpty) return player.hand[0];

    // Mélange aléatoire → stratégie totalement basique.
    hand.shuffle(random);
    return hand[0];
  }

  @override
  int chooseExcuseValue(Player player, GameState gameState) {
    // Décision purement aléatoire : 0 (perdre le pli) ou 22 (le gagner).
    return random.nextBool() ? 0 : 22;
  }
}

class MediumStrategy extends AIStrategy {
  @override
  int makeBid(Player player, int cardsInHand, List<int> existingBids, int totalCards, GameState gameState) {
    // Nombre total d’atouts.
    int trumpCount = player.hand.where((c) => c.isTrump).length;

    // Excuse (Fou).
    int foolCount = player.hand.where((c) => c.isFool).length;

    // Atouts forts : ici valeur >= 15.
    int strongTrumps = player.hand.where((c) {
      if (c is TrumpCard) return c.value >= 15;
      return false;
    }).length;

    // Formule simple : combine atouts, gros atouts et l'Excuse.
    double estimate =
        trumpCount * 0.7 + strongTrumps * 0.2 + foolCount * 0.3;

    int finalBid = estimate.round().clamp(0, cardsInHand);

    // Variabilité légère pour éviter un comportement trop prévisible.
    finalBid = (finalBid + random.nextInt(2)).clamp(0, cardsInHand);

    // Empêche d’atteindre exactement la somme totale.
    int sumBids = existingBids.fold(0, (a, b) => a + b);
    if (sumBids + finalBid == totalCards) {
      finalBid = (finalBid > 0) ? finalBid - 1 : finalBid + 1;
    }

    return finalBid.clamp(0, cardsInHand);
  }

  @override
  Card chooseCard(Player player, GameState gameState) {
    List<Card> hand = List.from(player.hand);
    if (hand.isEmpty) return player.hand[0];

    // Trie main du plus faible au plus fort.
    hand.sort(compareCards);

    // Si l’IA ouvre le pli → joue une carte moyenne.
    if (gameState.currentTrickCards.isEmpty) {
      int midIndex = hand.length ~/ 2;
      return hand[midIndex];
    }

    // Détermine si l’IA doit encore gagner des plis.
    bool needsToWin = player.currentBid != null &&
        player.tricksWon < player.currentBid!;

    // Si elle doit gagner un pli → joue la plus faible carte qui peut gagner.
    if (needsToWin) {
      for (int i = 0; i < hand.length; i++) {
        if (canWinTrick(hand[i], gameState)) {
          return hand[i];
        }
      }
      // Si aucune carte ne peut gagner → joue la plus forte.
      return hand.last;
    }

    // Sinon joue la plus faible carte (pour perdre / économiser ses forces).
    return hand.first;
  }

  @override
  int chooseExcuseValue(Player player, GameState gameState) {
    // Vérifie si l’IA doit encore gagner un pli.
    bool needsToWin = player.currentBid != null &&
        player.tricksWon < player.currentBid!;

    if (needsToWin) {
      Card? currentWinner = getCurrentWinningCard(gameState);
      if (currentWinner == null) return 22;

      // Utilise l’Excuse comme atout 22 si cela peut battre l’atout actuel.
      if (currentWinner is TrumpCard && currentWinner.value < 22) {
        return 22;
      }
    }

    // Sinon joue l’Excuse en valeur 0 (se protège).
    return 0;
  }
}
