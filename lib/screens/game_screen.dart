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
import '../managers/bidding_phase_manager.dart';
import '../managers/playing_phase_manager.dart';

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
  late BiddingPhaseManager biddingManager;
  late PlayingPhaseManager playingManager;

  bool biddingPhase = true;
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
    biddingManager = BiddingPhaseManager(
      gameState: gameState,
      aiPlayer: aiPlayer,
    );
    playingManager = PlayingPhaseManager(
      gameState: gameState,
      aiPlayer: aiPlayer,
    );
    _startNewRound();
  }

  void _startNewRound() {
    setState(() {
      gameState.dealCards();
      biddingPhase = true;
      biddingManager.startBidding();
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

  void _processBidding() async {
    if (biddingManager.isComplete) {
      setState(() {
        biddingPhase = false;
        gameState.currentPlayerIndex =
            (gameState.dealerIndex + 1) % gameState.numberOfPlayers;
      });
      _processNextPlay();
      return;
    }

    if (biddingManager.isHumanTurn) {
      setState(() {
        // Le widget va détecter que c'est le tour du joueur humain
      });
    } else {
      await biddingManager.processAIBid();
      if (!mounted) return;
      setState(() {});
      _processBidding();
    }
  }

  void _onBidSelected(int bid) {
    setState(() {
      biddingManager.handleHumanBid(bid);
    });
    _processBidding();
  }

  void _processNextPlay() async {
    if (playingManager.isRoundComplete) {
      playingManager.updateScores();

      if (gameState.gameOver) {
        await Future.delayed(GameConstants.gameOverDialogDelay);
        if (!mounted) return;
        _showGameOverDialog();
        return;
      }

      playingManager.nextRound();
      _startNewRound();
      return;
    }

    if (playingManager.isTrickComplete) {
      await Future.delayed(GameConstants.trickCompletionDelay);
      if (!mounted) return;
      setState(() {
        playingManager.completeTrick();
      });
      _processNextPlay();
      return;
    }

    if (playingManager.isHumanTurn) {
      setState(() {
        waitingForHumanPlay = true;
        selectedCard = null;
      });
    } else {
      await playingManager.processAIPlay();
      if (!mounted) return;
      setState(() {});
      _processNextPlay();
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
        playingManager.playHumanCard(human, selectedCard!);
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
              playingManager.playHumanCard(human, foolCard);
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
    bool isHumanTurnToBid = biddingPhase && biddingManager.isHumanTurn;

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
                        biddingPlayerIndex: biddingManager.biddingPlayerIndex,
                      )
                    : biddingPhase
                    ? BiddingPhaseDisplay(
                        players: gameState.players,
                        biddingPlayerIndex: biddingManager.biddingPlayerIndex,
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
                  bids: biddingManager.bids,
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
