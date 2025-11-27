import 'dart:math';
import '../card.dart';
import '../player.dart';
import '../game_state.dart';
import 'basic_strategies.dart';
import 'advanced_strategies.dart';

enum DifficultyLevel { easy, hard, expert }

abstract class AIStrategy {
  final Random random = Random();

  int makeBid(
    Player player,
    int cardsInHand,
    List<int> existingBids,
    int totalCards,
    GameState gameState,
  );
  Card chooseCard(Player player, GameState gameState);
  int chooseExcuseValue(Player player, GameState gameState);

  Card? getCurrentWinningCard(GameState gameState) {
    if (gameState.currentTrickCards.isEmpty) return null;

    Card winner = gameState.currentTrickCards[0];
    for (int i = 1; i < gameState.currentTrickCards.length; i++) {
      if (gameState.currentTrickCards[i].compareTo(winner) > 0) {
        winner = gameState.currentTrickCards[i];
      }
    }
    return winner;
  }

  int compareCards(Card a, Card b) {
    if (a is TrumpCard && b is TrumpCard) {
      return a.value.compareTo(b.value);
    }
    if (a is TrumpCard && !b.isTrump) return 1;
    if (!a.isTrump && b is TrumpCard) return -1;
    if (a.isFool) return -1;
    if (b.isFool) return 1;
    return 0;
  }

  bool canWinTrick(Card card, GameState gameState) {
    Card? currentWinner = getCurrentWinningCard(gameState);
    if (currentWinner == null) return true;
    return card.compareTo(currentWinner) > 0;
  }

  /// Récupère les cartes visibles des adversaires
  /// Utile pour le blind round où on peut voir les cartes des autres
  List<Card> getOpponentCards(Player player, GameState gameState) {
    List<Card> visibleCards = [];
    for (var p in gameState.players) {
      if (p != player) {
        visibleCards.addAll(p.hand);
      }
    }
    return visibleCards;
  }
}

class AIStrategyFactory {
  static AIStrategy create(DifficultyLevel level) {
    switch (level) {
      case DifficultyLevel.easy:
        return EasyStrategy();
      case DifficultyLevel.hard:
        return HardStrategy();
      case DifficultyLevel.expert:
        return ExpertStrategy();
    }
  }
}
