import 'package:flutter/material.dart' hide Card;
import '../models/game_state.dart';
import '../models/ai_player.dart';
import '../models/player.dart';
import '../models/card.dart';
import '../widgets/playing_card_view.dart';
import '../widgets/bid_dialog.dart';
import '../widgets/score_board.dart';

// Écran principal du jeu
class GameScreen extends StatefulWidget {
  final int numberOfPlayers;

  const GameScreen({super.key, required this.numberOfPlayers});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState gameState;
  late AIPlayer aiPlayer;
  bool biddingPhase = true;
  int biddingPlayerIndex = 0;
  List<int> bids = [];
  bool waitingForHumanPlay = false;
  Card? selectedCard;

  @override
  void initState() {
    super.initState();
    gameState = GameState(numberOfPlayers: widget.numberOfPlayers);
    aiPlayer = AIPlayer();
    _startNewRound();
  }

  void _startNewRound() {
    setState(() {
      gameState.dealCards();
      biddingPhase = true;
      biddingPlayerIndex = (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      bids = [];
      waitingForHumanPlay = false;
      selectedCard = null;
    });

    // Si dernier tour, montrer les cartes
    if (gameState.isLastRound) {
      gameState.showingCardsBeforeBid = true;
      Future.delayed(const Duration(seconds: 3), () {
        setState(() {
          gameState.showingCardsBeforeBid = false;
        });
        _processBidding();
      });
    } else {
      _processBidding();
    }
  }

  void _processBidding() {
    if (bids.length == gameState.numberOfPlayers) {
      // Annonces terminées
      setState(() {
        biddingPhase = false;
        gameState.currentPlayerIndex = (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      });
      _processNextPlay();
      return;
    }

    Player currentPlayer = gameState.players[biddingPlayerIndex];

    if (currentPlayer.isHuman) {
      _showBidDialog();
    } else {
      // IA fait son annonce
      Future.delayed(const Duration(milliseconds: 500), () {
        int bid = aiPlayer.makeBid(
          currentPlayer,
          gameState.getCardsPerRound(),
          bids,
          gameState.getCardsPerRound(),
        );

        setState(() {
          currentPlayer.currentBid = bid;
          bids.add(bid);
          biddingPlayerIndex = (biddingPlayerIndex + 1) % gameState.numberOfPlayers;
        });

        _processBidding();
      });
    }
  }

  void _showBidDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BidDialog(
        maxBid: gameState.getCardsPerRound(),
        existingBids: bids,
        totalCards: gameState.getCardsPerRound(),
        onBidSelected: (bid) {
          setState(() {
            gameState.players[biddingPlayerIndex].currentBid = bid;
            bids.add(bid);
            biddingPlayerIndex = (biddingPlayerIndex + 1) % gameState.numberOfPlayers;
          });
          _processBidding();
        },
      ),
    );
  }

  void _processNextPlay() {
    if (gameState.currentTrick >= gameState.getCardsPerRound()) {
      // Tour terminé
      gameState.updateScores();

      if (gameState.currentRound >= 5) {
        gameState.checkGameOver();
        if (gameState.gameOver) {
          _showGameOverDialog();
          return;
        }
      }

      gameState.dealerIndex = (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      gameState.nextRound();
      _startNewRound();
      return;
    }

    if (gameState.currentTrickCards.length == gameState.numberOfPlayers) {
      // Pli terminé
      Future.delayed(const Duration(seconds: 2), () {
        setState(() {
          gameState.completeTrick();
        });
        _processNextPlay();
      });
      return;
    }

    Player currentPlayer = gameState.players[gameState.currentPlayerIndex];

    if (currentPlayer.isHuman) {
      setState(() {
        waitingForHumanPlay = true;
        selectedCard = null;
      });
    } else {
      // IA joue
      Future.delayed(const Duration(milliseconds: 800), () {
        Card card = aiPlayer.chooseCard(currentPlayer, gameState);
        setState(() {
          gameState.playCard(currentPlayer, card);
          gameState.currentPlayerIndex = (gameState.currentPlayerIndex + 1) % gameState.numberOfPlayers;
        });
        _processNextPlay();
      });
    }
  }

  void _onCardTapped(Card card) {
    if (!waitingForHumanPlay) return;

    Player human = gameState.players.firstWhere((p) => p.isHuman);

    if (!gameState.canPlayCard(human, card)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vous ne pouvez pas jouer cette carte !'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() {
      selectedCard = card;
    });
  }

  void _onPlaySelectedCard() {
    if (selectedCard == null) return;

    Player human = gameState.players.firstWhere((p) => p.isHuman);

    setState(() {
      gameState.playCard(human, selectedCard!);
      gameState.currentPlayerIndex = (gameState.currentPlayerIndex + 1) % gameState.numberOfPlayers;
      waitingForHumanPlay = false;
      selectedCard = null;
    });

    _processNextPlay();
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Partie terminée !'),
        content: Text(
          '${gameState.winner!.name} gagne avec ${gameState.winner!.score} points !',
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Retour au menu'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                gameState = GameState(numberOfPlayers: widget.numberOfPlayers);
                _startNewRound();
              });
            },
            child: const Text('Nouvelle partie'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tour ${gameState.currentRound}/5'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Tableau des scores
          ScoreBoard(players: gameState.players),

          const SizedBox(height: 10),

          // Zone de jeu centrale
          Expanded(
            child: _buildGameArea(),
          ),

          // Main du joueur humain
          _buildHumanHand(),
        ],
      ),
    );
  }

  Widget _buildGameArea() {
    if (biddingPhase) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Phase d\'annonces',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ...gameState.players.asMap().entries.map((entry) {
              int idx = entry.key;
              Player player = entry.value;
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  '${player.name}: ${player.currentBid ?? "..."}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: idx == biddingPlayerIndex ? FontWeight.bold : FontWeight.normal,
                    color: idx == biddingPlayerIndex ? Colors.green : Colors.black,
                  ),
                ),
              );
            }),
          ],
        ),
      );
    }

    // Affichage des cartes jouées
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Pli ${gameState.currentTrick + 1}/${gameState.getCardsPerRound()}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            children: gameState.currentTrickCards.asMap().entries.map((entry) {
              int idx = entry.key;
              Card card = entry.value;
              int playerIdx = gameState.currentTrickPlayerIndices[idx];

              return Column(
                children: [
                  Text(
                    gameState.players[playerIdx].name,
                    style: const TextStyle(fontSize: 12),
                  ),
                  PlayingCardView(
                    card: card,
                    showFront: true,
                    width: 60,
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHumanHand() {
    Player human = gameState.players.firstWhere((p) => p.isHuman);

    if (human.hand.isEmpty) {
      return const SizedBox(height: 100);
    }

    return Container(
      color: Colors.green.shade100,
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Text(
            'Votre annonce: ${human.currentBid ?? "?"} - Plis: ${human.tricksWon}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: human.hand.map((card) {
                bool isSelected = card == selectedCard;
                bool canPlay = waitingForHumanPlay && gameState.canPlayCard(human, card);

                return GestureDetector(
                  onTap: () => _onCardTapped(card),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      border: isSelected
                          ? Border.all(color: Colors.blue, width: 3)
                          : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Opacity(
                      opacity: canPlay || !waitingForHumanPlay ? 1.0 : 0.5,
                      child: PlayingCardView(
                        card: card,
                        showFront: !gameState.isLastRound || !gameState.showingCardsBeforeBid,
                        width: 70,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          if (waitingForHumanPlay && selectedCard != null) ...[
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _onPlaySelectedCard,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Jouer la carte'),
            ),
          ],
        ],
      ),
    );
  }
}