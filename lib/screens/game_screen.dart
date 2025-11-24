import 'package:flutter/material.dart' hide Card;
import 'package:provider/provider.dart';
import '../services/sound_service.dart';
import '../models/game_state.dart';
import '../models/ai_player.dart';
import '../models/strategy/ai_strategy.dart';
import '../models/player.dart';
import '../models/card.dart';
import '../themes/app_themes.dart';
import '../widgets/playing_card_view.dart';
import '../widgets/bid_dialog.dart';
import '../widgets/excuse_value_dialog.dart';
import '../widgets/score_board.dart';
import '../services/theme_service.dart';

class GameScreen extends StatefulWidget {
  final int numberOfPlayers;
  final DifficultyLevel difficulty;

  const GameScreen({
    super.key,
    required this.numberOfPlayers,
    this.difficulty = DifficultyLevel.expert,
  });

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
    aiPlayer = AIPlayer(difficulty: widget.difficulty);
    _startNewRound();
  }

  /// Démarre un nouveau tour
  /// Réinitialise l'état et distribue les cartes
  void _startNewRound() {
    setState(() {
      gameState.dealCards();
      biddingPhase = true;
      biddingPlayerIndex = (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      bids = [];
      waitingForHumanPlay = false;
      selectedCard = null;
    });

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

  /// Traite la phase d'annonces
  /// Gère les tours des joueurs pour faire leurs annonces
  void _processBidding() {
    if (bids.length == gameState.numberOfPlayers) {
      setState(() {
        biddingPhase = false;
        gameState.currentPlayerIndex = (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      });
      _processNextPlay();
      return;
    }

    Player currentPlayer = gameState.players[biddingPlayerIndex];

    if (currentPlayer.isHuman) {
      // On ne montre plus le dialog immédiatement, on attend que l'UI soit prête
      setState(() {});
    } else {
      Future.delayed(const Duration(milliseconds: 500), () {
        if(!mounted) return; // check si le widget est toujours là
        int bid = aiPlayer.makeBid(
          currentPlayer,
          gameState.getCardsPerRound(),
          bids,
          gameState.getCardsPerRound(),
          gameState,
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

  void _onBidSelected(int bid) {
    setState(() {
      gameState.players[biddingPlayerIndex].currentBid = bid;
      bids.add(bid);
      biddingPlayerIndex = (biddingPlayerIndex + 1) % gameState.numberOfPlayers;
      SoundService.playBid();
    });
    _processBidding();
  }

  /// Traite le prochain coup dans la partie
  /// Gère la fin du tour, la fin de la partie, et les tours des joueurs
  void _processNextPlay() {
    if (gameState.currentTrick >= gameState.getCardsPerRound()) {
      gameState.updateScores();
      gameState.evaluateGameEnd();

      if (gameState.gameOver) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if(!mounted) return; // check si le widget est toujours là
          _showGameOverDialog();
        });
        return;
      }

      gameState.dealerIndex = (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      gameState.nextRound();
      _startNewRound();
      return;
    }

    if (gameState.currentTrickCards.length == gameState.numberOfPlayers) {
      Future.delayed(const Duration(seconds: 2), () {
        if(!mounted) return; // check si le widget est toujours là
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
      Future.delayed(const Duration(milliseconds: 800), () {
        if(!mounted) return; // check si le widget est toujours là
        Card card = aiPlayer.chooseCard(currentPlayer, gameState);

        if (card.isFool && card is FoolCard) {
          int excuseValue = aiPlayer.chooseExcuseValue(currentPlayer, gameState);
          card.setValue(excuseValue);
        }

        setState(() {
          gameState.playCard(currentPlayer, card);
          gameState.currentPlayerIndex = (gameState.currentPlayerIndex + 1) % gameState.numberOfPlayers;
        });
        _processNextPlay();
      });
    }
  }

  /// Gère la sélection d'une carte par le joueur humain
  /// Appelé lors du tap sur une carte
  /// Paramètres:
  /// - [card] : la carte sélectionnée
  void _onCardTapped(Card card) {
    if (!waitingForHumanPlay) return;

    setState(() {
      selectedCard = card;
    });
  }

  /// Joue la carte sélectionnée par le joueur humain
  void _onPlaySelectedCard() {
    if (selectedCard == null) return;

    Player human = gameState.players.firstWhere((p) => p.isHuman);

    if (selectedCard!.isFool) {
      _showExcuseValueDialog(human, selectedCard as FoolCard);
    } else {
      setState(() {
        gameState.playCard(human, selectedCard!);
        gameState.currentPlayerIndex = (gameState.currentPlayerIndex + 1) % gameState.numberOfPlayers;
        waitingForHumanPlay = false;
        selectedCard = null;
      });
      _processNextPlay();
    }
  }

  /// Affiche la boîte de dialogue pour choisir la valeur de l'Excuse
  /// - [human] : le joueur humain
  /// - [foolCard] : la carte Excuse jouée
  void _showExcuseValueDialog(Player human, FoolCard foolCard) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          PopScope(
            canPop: false,
            child: ExcuseValueDialog(
              onValueSelected: (value) {
                foolCard.setValue(value);
                setState(() {
                  gameState.playCard(human, foolCard);
                  gameState.currentPlayerIndex = (gameState.currentPlayerIndex + 1) % gameState.numberOfPlayers;
                  waitingForHumanPlay = false;
                  selectedCard = null;
                });
                _processNextPlay();
              },
            ),
          ),
    );
  }

  /// Affiche la boîte de dialogue de fin de partie
  void _showGameOverDialog() {
    if (gameState.winner!.isHuman) {
      SoundService.playWin();
    } else {
      SoundService.playGameOver();
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          AlertDialog(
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
                    aiPlayer = AIPlayer(difficulty: widget.difficulty);
                    _startNewRound();
                  });
                },
                child: const Text('Nouvelle partie'),
              ),
            ],
          ),
    );
  }

  /// Retourne le label de la difficulté en français
  String _getDifficultyLabel() {
    switch (widget.difficulty) {
      case DifficultyLevel.easy:
        return 'Facile';
      case DifficultyLevel.hard:
        return 'Difficile';
      case DifficultyLevel.expert:
        return 'Expert';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeService>(context).isDarkMode(context);
    Player human = gameState.players.firstWhere((p) => p.isHuman);
    bool isHumanTurnToBid = biddingPhase &&
        gameState.players[biddingPlayerIndex].isHuman;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('Tour ${gameState.currentRound}/5'),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withAlpha(26)
                    : Colors.white.withAlpha(51),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                _getDifficultyLabel(),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: isDark
            ? Theme.of(context).appBarTheme.backgroundColor
            : AppThemes.primaryColor.shade700,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        bottom: true,
        child: Column(
          children: [
            ScoreBoard(players: gameState.players),
            const SizedBox(height: 10),
            Expanded(
              child: _buildGameArea(isDark),
            ),
            _buildHumanHand(isDark, human),
            if (isHumanTurnToBid)
              _buildBidArea(isDark),
          ],
        ),
      ),
    );
  }

  List<BoxShadow> _buildExcuseGlow(Card card) {
    if (card is FoolCard && card.chosenValue != null) {
      return [
        BoxShadow(
          color: card.chosenValue == 22
              ? Colors.green.withAlpha(179)
              : Colors.red.withAlpha(179),
          blurRadius: 20,
          spreadRadius: 5,
        ),
      ];
    }
    return [];
  }

  Widget _buildGameArea(bool isDark) {
    if (biddingPhase) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Phase d\'annonces',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 20),
            ...gameState.players
                .asMap()
                .entries
                .map((entry) {
              int idx = entry.key;
              Player player = entry.value;
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  '${player.name}: ${player.currentBid ?? "..."}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: idx == biddingPlayerIndex
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: idx == biddingPlayerIndex
                        ? AppThemes.primaryColor
                        : (isDark ? Colors.white70 : Colors.black),
                  ),
                ),
              );
            }),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Pli ${gameState.currentTrick + 1}/${gameState.getCardsPerRound()}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: gameState.currentTrickCards
                .asMap()
                .entries
                .map((entry) {
              int idx = entry.key;
              Card card = entry.value;
              int playerIdx = gameState.currentTrickPlayerIndices[idx];

              return Column(
                children: [
                  Text(
                    gameState.players[playerIdx].name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: _buildExcuseGlow(card),
                    ),
                    child: PlayingCardView(
                      card: card,
                      width: 70,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHumanHand(bool isDark, Player human) {
    return Container(
      width: double.infinity,
      color: waitingForHumanPlay
          ? (isDark ? AppThemes.primaryColor.shade800 : AppThemes.primaryColor.shade300)
          : (isDark ? AppThemes.primaryColor.shade900 : AppThemes.primaryColor.shade200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!biddingPhase)
            Text(
              'Votre annonce: ${human.currentBid ?? "?"} - Plis: ${human.tricksWon}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          if (!biddingPhase)
            const SizedBox(height: 8),
          SizedBox(
            height: 118,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: human.hand.map((card) {
                  bool isSelected = card == selectedCard;

                  return GestureDetector(
                    onTap: () => _onCardTapped(card),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: isSelected ? 0 : 10,
                      ),
                      decoration: BoxDecoration(
                        border: isSelected
                            ? Border.all(color: AppThemes.primaryColor, width: 3)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: PlayingCardView(
                        card: card,
                        width: 70,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          if (!biddingPhase)
            const SizedBox(height: 8),
          if (!biddingPhase)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: (waitingForHumanPlay && selectedCard != null) ? 1.0 : 0.0,
              child: IgnorePointer(
                ignoring: !(waitingForHumanPlay && selectedCard != null),
                child: ElevatedButton.icon(
                  onPressed: _onPlaySelectedCard,
                  icon: const Icon(Icons.play_arrow, size: 20),
                  label: const Text(
                      'Jouer la carte', style: TextStyle(fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemes.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    minimumSize: const Size(0, 40),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Nouvelle zone d'annonce qui s'affiche au-dessus des cartes
  Widget _buildBidArea(bool isDark) {
    int sumBids = bids.fold(0, (a, b) => a + b);
    int totalCards = gameState.getCardsPerRound();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemes.primaryColor.shade800 : AppThemes.primaryColor.shade100,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(77),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Faites votre annonce',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(totalCards + 1, (index) {
              bool isInvalid = (sumBids + index) == totalCards;
              return ElevatedButton(
                onPressed: isInvalid ? null : () => _onBidSelected(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isInvalid ? Colors.grey : AppThemes.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(50, 50),
                  padding: const EdgeInsets.all(12),
                ),
                child: Text(
                  '$index',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}