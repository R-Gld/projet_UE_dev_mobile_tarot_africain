import 'package:flutter/material.dart';
import '../../models/player.dart';
import '../../constants/app_strings.dart';

/// Dialog affiché à la fin de la partie
class GameOverDialog extends StatelessWidget {
  final Player winner;
  final VoidCallback onBackToMenu;
  final VoidCallback onNewGame;

  const GameOverDialog({
    super.key,
    required this.winner,
    required this.onBackToMenu,
    required this.onNewGame,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.gameOverTitle),
      content: Text(
        AppStrings.winnerMessage(winner.name, winner.score),
        style: const TextStyle(fontSize: 18),
      ),
      actions: [
        TextButton(
          onPressed: onBackToMenu,
          child: const Text(AppStrings.backToMenuButton),
        ),
        ElevatedButton(
          onPressed: onNewGame,
          child: const Text(AppStrings.newGameButton),
        ),
      ],
    );
  }
}
