import 'package:flutter/material.dart' hide Card;
import 'package:provider/provider.dart';
import '../services/sound_service.dart';
import '../models/game_state.dart';
import '../models/ai_player.dart';
import '../models/strategy/ai_strategy.dart';
import '../models/player.dart';
import '../models/card.dart';
import '../themes/app_themes.dart';
import '../widgets/dialogs/excuse_value_dialog.dart';
import '../widgets/game/score_board.dart';
import '../widgets/dialogs/game_over_dialog.dart';
import '../widgets/bidding/bidding_phase_widget.dart';
import '../widgets/game/game_play_widget.dart';
import '../widgets/game/human_hand_widget.dart';
import '../widgets/bidding/blind_round_bidding_widget.dart';
import '../services/theme_service.dart';
import '../constants/game_constants.dart';
import '../constants/app_strings.dart';

class GameScreen extends StatefulWidget {
  final int numberOfPlayers;
  final DifficultyLevel difficulty;
  final int initialLives;

  const GameScreen({
    super.key,
    required this.numberOfPlayers,
    this.difficulty = DifficultyLevel.expert,
    this.initialLives = GameConstants.defaultLives,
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
    gameState = GameState(
      numberOfPlayers: widget.numberOfPlayers,
      initialLives: widget.initialLives,
    );
    aiPlayer = AIPlayer(difficulty: widget.difficulty);
    _startNewRound();
  }

  void _startNewRound() {
    setState(() {
      gameState.dealCards();
      biddingPhase = true;
      biddingPlayerIndex =
          (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      bids = [];
      waitingForHumanPlay = false;
      selectedCard = null;
    });

    if (gameState.isLastRound) {
      setState(() {
        gameState.showingCardsBeforeBid = false;
      });
    }
    _processBidding();
  }

  void _processBidding() {
    if (bids.length == gameState.numberOfPlayers) {
      setState(() {
        biddingPhase = false;
        gameState.currentPlayerIndex =
            (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      });
      _processNextPlay();
      return;
    }

    Player currentPlayer = gameState.players[biddingPlayerIndex];

    if (currentPlayer.isHuman) {
      // On ne montre plus le dialog immédiatement, on attend que l'UI soit prête
      setState(() {
        // Le widget va détecter que c'est le tour du joueur humain
      });
    } else {
      Future.delayed(GameConstants.aiBidDelay, () {
        if (!mounted) return;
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
          biddingPlayerIndex =
              (biddingPlayerIndex + 1) % gameState.numberOfPlayers;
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

  void _processNextPlay() {
    if (gameState.currentTrick >= gameState.getCardsPerRound()) {
      gameState.updateScores();
      gameState.evaluateGameEnd();

      if (gameState.gameOver) {
        Future.delayed(GameConstants.gameOverDialogDelay, () {
          if (!mounted) return;
          _showGameOverDialog();
        });
        return;
      }

      gameState.dealerIndex =
          (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      gameState.nextRound();
      _startNewRound();
      return;
    }

    if (gameState.currentTrickCards.length == gameState.numberOfPlayers) {
      Future.delayed(GameConstants.trickCompletionDelay, () {
        if (!mounted) return;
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
      Future.delayed(GameConstants.aiPlayDelay, () {
        if (!mounted) return;
        Card card = aiPlayer.chooseCard(currentPlayer, gameState);

        if (card.isFool && card is FoolCard) {
          int excuseValue = aiPlayer.chooseExcuseValue(
            currentPlayer,
            gameState,
          );
          card.setValue(excuseValue);
        }

        setState(() {
          gameState.playCard(currentPlayer, card);
          gameState.currentPlayerIndex =
              (gameState.currentPlayerIndex + 1) % gameState.numberOfPlayers;
        });
        _processNextPlay();
      });
    }
  }

  void _onCardTapped(Card card) {
    if (!waitingForHumanPlay) return;

    setState(() {
      selectedCard = card;
    });
  }

  void _onPlaySelectedCard() {
    if (selectedCard == null) return;

    Player human = gameState.players.firstWhere((p) => p.isHuman);

    if (selectedCard!.isFool) {
      _showExcuseValueDialog(human, selectedCard as FoolCard);
    } else {
      setState(() {
        gameState.playCard(human, selectedCard!);
        gameState.currentPlayerIndex =
            (gameState.currentPlayerIndex + 1) % gameState.numberOfPlayers;
        waitingForHumanPlay = false;
        selectedCard = null;
      });
      _processNextPlay();
    }
  }

  void _showExcuseValueDialog(Player human, FoolCard foolCard) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: ExcuseValueDialog(
          onValueSelected: (value) {
            foolCard.setValue(value);
            setState(() {
              gameState.playCard(human, foolCard);
              gameState.currentPlayerIndex =
                  (gameState.currentPlayerIndex + 1) %
                  gameState.numberOfPlayers;
              waitingForHumanPlay = false;
              selectedCard = null;
            });
            _processNextPlay();
          },
        ),
      ),
    );
  }

  void _showGameOverDialog() {
    if (gameState.winner!.isHuman) {
      SoundService.playWin();
    } else {
      SoundService.playGameOver();
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameOverDialog(
        winner: gameState.winner!,
        onBackToMenu: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
        onNewGame: () {
          Navigator.pop(context);
          setState(() {
            gameState = GameState(
              numberOfPlayers: widget.numberOfPlayers,
              initialLives: widget.initialLives,
            );
            aiPlayer = AIPlayer(difficulty: widget.difficulty);
            _startNewRound();
          });
        },
      ),
    );
  }

  String _getDifficultyLabel() {
    switch (widget.difficulty) {
      case DifficultyLevel.easy:
        return AppStrings.difficultyEasy;
      case DifficultyLevel.hard:
        return AppStrings.difficultyHard;
      case DifficultyLevel.expert:
        return AppStrings.difficultyExpert;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeService>(context).isDarkMode(context);
    Player human = gameState.players.firstWhere((p) => p.isHuman);
    bool isHumanTurnToBid =
        biddingPhase && gameState.players[biddingPlayerIndex].isHuman;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        final bool? shouldQuit = await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text(AppStrings.quitDialogTitle),
              content: const Text(AppStrings.quitDialogMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text(AppStrings.cancelButton),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text(AppStrings.quitButton),
                ),
              ],
            );
          },
        );

        if (shouldQuit == true && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Text(
                AppStrings.roundCounter(
                  gameState.currentRound,
                  GameConstants.totalRounds,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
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
                child: gameState.isLastRound
                    ? BlindRoundBiddingWidget(
                        opponents: gameState.players
                            .where((p) => !p.isHuman)
                            .toList(),
                        allPlayers: gameState.players,
                        isDark: isDark,
                        currentTrickCards: gameState.currentTrickCards,
                        currentTrickPlayerIndices:
                            gameState.currentTrickPlayerIndices,
                        currentTrick: gameState.currentTrick,
                        cardsPerRound: gameState.getCardsPerRound(),
                        biddingPhase: biddingPhase,
                        biddingPlayerIndex: biddingPlayerIndex,
                      )
                    : biddingPhase
                    ? BiddingPhaseDisplay(
                        players: gameState.players,
                        biddingPlayerIndex: biddingPlayerIndex,
                        isDark: isDark,
                      )
                    : GamePlayWidget(
                        currentTrick: gameState.currentTrick,
                        cardsPerRound: gameState.getCardsPerRound(),
                        currentTrickCards: gameState.currentTrickCards,
                        currentTrickPlayerIndices:
                            gameState.currentTrickPlayerIndices,
                        players: gameState.players,
                        isDark: isDark,
                      ),
              ),
              // Affichage des cartes du joueur (toujours visible)
              HumanHandWidget(
                human: human,
                biddingPhase: biddingPhase,
                waitingForHumanPlay: waitingForHumanPlay,
                selectedCard: selectedCard,
                isDark: isDark,
                isLastRound: gameState.isLastRound,
                showingCardsBeforeBid: gameState.showingCardsBeforeBid,
                onCardTapped: _onCardTapped,
                onPlaySelectedCard: _onPlaySelectedCard,
              ),
              // Zone d'annonce qui s'affiche AU-DESSUS des cartes
              if (isHumanTurnToBid)
                BidArea(
                  bids: bids,
                  totalCards: gameState.getCardsPerRound(),
                  isDark: isDark,
                  onBidSelected: _onBidSelected,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
