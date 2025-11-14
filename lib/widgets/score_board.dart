import 'package:flutter/material.dart';
import '../models/player.dart';

// Tableau d'affichage des scores
class ScoreBoard extends StatelessWidget {
  final List<Player> players;

  const ScoreBoard({super.key, required this.players});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: players.map((player) {
          return Column(
            children: [
              Text(
                player.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: player.isHuman ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                decoration: BoxDecoration(
                  color: player.score <= 0
                      ? Colors.red.shade300
                      : Colors.green.shade300,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  '${player.score}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}