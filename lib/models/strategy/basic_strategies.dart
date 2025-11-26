import 'ai_strategy.dart';
import '../card.dart';
import '../player.dart';
import '../game_state.dart';

class EasyStrategy extends AIStrategy {
  @override
  int makeBid(
    Player player,
    int cardsInHand,
    List<int> existingBids,
    int totalCards,
    GameState gameState,
  ) {
    // Compte les atouts en main.
    int trumpCount = player.hand.where((c) => c.isTrump).length;

    // Estimation très simple : environ 60% des atouts -> plis potentiels.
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

    // Mélange aléatoire -> stratégie totalement basique.
    hand.shuffle(random);
    return hand[0];
  }

  @override
  int chooseExcuseValue(Player player, GameState gameState) {
    // Décision purement aléatoire : 0 (perdre le pli) ou 22 (le gagner).
    return random.nextBool() ? 0 : 22;
  }
}
