import '../models/game_state.dart';
import '../models/player.dart';
import '../models/card.dart';
import '../models/ai_player.dart';
import '../constants/game_constants.dart';

/// Gère la logique de la phase de jeu (après les enchères)
class PlayingPhaseManager {
  final GameState gameState;
  final AIPlayer aiPlayer;

  PlayingPhaseManager({required this.gameState, required this.aiPlayer});

  /// Vérifie si le tour est terminé
  bool get isTrickComplete =>
      gameState.currentTrickCards.length == gameState.numberOfPlayers;

  /// Vérifie si tous les plis du round sont terminés
  bool get isRoundComplete =>
      gameState.currentTrick >= gameState.getCardsPerRound();

  /// Obtient le joueur actuel
  Player get currentPlayer => gameState.players[gameState.currentPlayerIndex];

  /// Complète le pli actuel et passe au suivant
  void completeTrick() {
    gameState.completeTrick();
  }

  /// Passe au round suivant
  void nextRound() {
    gameState.dealerIndex =
        (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
    gameState.nextRound();
  }

  /// Met à jour les scores à la fin du round
  void updateScores() {
    gameState.updateScores();
    gameState.evaluateGameEnd();
  }

  /// Joue une carte pour le joueur humain
  void playHumanCard(Player human, Card card) {
    gameState.playCard(human, card);
    gameState.currentPlayerIndex =
        (gameState.currentPlayerIndex + 1) % gameState.numberOfPlayers;
  }

  /// Traite le jeu d'un joueur IA de manière asynchrone
  Future<Card> processAIPlay() async {
    await Future.delayed(GameConstants.aiPlayDelay);

    Card card = aiPlayer.chooseCard(currentPlayer, gameState);

    if (card.isFool && card is FoolCard) {
      int excuseValue = aiPlayer.chooseExcuseValue(currentPlayer, gameState);
      card.setValue(excuseValue);
    }

    gameState.playCard(currentPlayer, card);
    gameState.currentPlayerIndex =
        (gameState.currentPlayerIndex + 1) % gameState.numberOfPlayers;

    return card;
  }

  /// Vérifie si c'est au tour du joueur humain
  bool get isHumanTurn => currentPlayer.isHuman;
}
