import '../models/game_state.dart';
import '../models/player.dart';
import '../models/ai_player.dart';
import '../constants/game_constants.dart';
import '../services/sound_service.dart';

/// Gère la logique de la phase d'enchères
class BiddingPhaseManager {
  final GameState gameState;
  final AIPlayer aiPlayer;

  int biddingPlayerIndex = 0;
  List<int> bids = [];

  BiddingPhaseManager({required this.gameState, required this.aiPlayer});

  /// Initialise une nouvelle phase d'enchères
  void startBidding() {
    biddingPlayerIndex =
        (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
    bids = [];
  }

  /// Vérifie si la phase d'enchères est terminée
  bool get isComplete => bids.length == gameState.numberOfPlayers;

  /// Obtient le joueur actuel qui doit annoncer
  Player get currentPlayer => gameState.players[biddingPlayerIndex];

  /// Traite l'enchère d'un joueur humain
  void handleHumanBid(int bid) {
    currentPlayer.currentBid = bid;
    bids.add(bid);
    biddingPlayerIndex = (biddingPlayerIndex + 1) % gameState.numberOfPlayers;
    SoundService.playBid();
  }

  /// Traite l'enchère d'un joueur IA de manière asynchrone
  Future<void> processAIBid() async {
    await Future.delayed(GameConstants.aiBidDelay);

    int bid = aiPlayer.makeBid(
      currentPlayer,
      gameState.getCardsPerRound(),
      bids,
      gameState.getCardsPerRound(),
      gameState,
    );

    currentPlayer.currentBid = bid;
    bids.add(bid);
    biddingPlayerIndex = (biddingPlayerIndex + 1) % gameState.numberOfPlayers;
  }

  /// Vérifie si c'est au tour du joueur humain
  bool get isHumanTurn => !isComplete && currentPlayer.isHuman;
}
