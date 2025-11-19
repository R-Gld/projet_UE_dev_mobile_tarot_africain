import 'card.dart';
import 'player.dart';
import 'game_state.dart';
import 'strategy/ai_strategy.dart';

/// Intelligence artificielle pour les robots
/// Utilise maintenant un système de stratégies paramétrables
class AIPlayer {
  final AIStrategy strategy;

  /// Crée une IA avec une stratégie spécifique
  AIPlayer({DifficultyLevel difficulty = DifficultyLevel.medium})
      : strategy = AIStrategyFactory.create(difficulty);

  /// Crée une IA avec une stratégie personnalisée
  AIPlayer.withStrategy(this.strategy);

  /// Fait une annonce selon la stratégie
  int makeBid(Player player, int cardsInHand, List<int> existingBids, int totalCards, GameState gameState) {
    return strategy.makeBid(player, cardsInHand, existingBids, totalCards, gameState);
  }

  /// Choisit une carte à jouer selon la stratégie
  Card chooseCard(Player player, GameState gameState) {
    return strategy.chooseCard(player, gameState);
  }

  /// Choisit la valeur de l'Excuse (0 ou 22) selon la stratégie
  int chooseExcuseValue(Player player, GameState gameState) {
    return strategy.chooseExcuseValue(player, gameState);
  }
}