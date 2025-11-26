import 'card.dart';
import 'player.dart';
import 'game_state.dart';
import 'strategy/ai_strategy.dart';

/// Intelligence artificielle pour les robots
/// Utilise maintenant un système de stratégies paramétrables
class AIPlayer {
  final AIStrategy strategy;

  /// Crée une IA avec une stratégie spécifique
  AIPlayer({DifficultyLevel difficulty = DifficultyLevel.hard})
    : strategy = AIStrategyFactory.create(difficulty);

  /// Crée une IA avec une stratégie personnalisée
  AIPlayer.withStrategy(this.strategy);

  /// Fait une annonce selon la stratégie
  /// Prends en paramètre:
  /// - [player]: le joueur IA
  /// - [cardsInHand]: le nombre de cartes en main
  /// - [existingBids]: les annonces déjà faites par les autres joueurs
  /// - [totalCards]: le nombre total de cartes distribuées
  /// - [gameState]: l'état actuel du jeu
  /// Retourne l'annonce choisie
  int makeBid(
    Player player,
    int cardsInHand,
    List<int> existingBids,
    int totalCards,
    GameState gameState,
  ) {
    return strategy.makeBid(
      player,
      cardsInHand,
      existingBids,
      totalCards,
      gameState,
    );
  }

  /// Choisit une carte à jouer selon la stratégie
  /// Prends en paramètre:
  /// - [player]: le joueur IA
  /// - [gameState]: l'état actuel du jeu
  /// Retourne la carte choisie
  Card chooseCard(Player player, GameState gameState) {
    return strategy.chooseCard(player, gameState);
  }

  /// Choisit la valeur de l'Excuse (0 ou 22) selon la stratégie
  /// Prends en paramètre:
  /// - [player]: le joueur IA
  /// - [gameState]: l'état actuel du jeu
  /// Retourne la valeur choisie
  int chooseExcuseValue(Player player, GameState gameState) {
    return strategy.chooseExcuseValue(player, gameState);
  }
}
