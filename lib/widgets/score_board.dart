import 'package:flutter/material.dart' hide Card;
import '../models/player.dart';

class ScoreBoard extends StatelessWidget {
  final List<Player> players;

  const ScoreBoard({super.key, required this.players});

  /// Texte correspondant au rang du score
  String _rankText(int score) {
    if (score >= 14) return "A"; // As
    if (score == 13) return "K"; // Roi
    if (score == 12) return "C"; // Cavalier
    if (score == 11) return "V"; // Valet
    return score.clamp(2, 10).toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: players.map((player) {
            String rankText = _rankText(player.score);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  Text(
                    player.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: player.isHuman ? FontWeight.bold : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),

            /*// --- mini carte remplaçant PlayingCardView ---
                  Container(
                    width: 50,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: player.score <= 0
                            ? Colors.red
                            : (player.isHuman ? Colors.blue : Colors.grey),
                        width: player.isHuman ? 2 : 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      rankText,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),

                  const SizedBox(height: 3),*/

                  // Score numérique en dessous
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: player.score <= 0
                          ? Colors.red.shade300
                          : Colors.green.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      rankText, //'''${player.score}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
