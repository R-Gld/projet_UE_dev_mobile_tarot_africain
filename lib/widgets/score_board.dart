import 'package:flutter/material.dart' hide Card;
import 'package:provider/provider.dart';
import '../models/player.dart';
import '../services/theme_service.dart';
import '../themes/app_themes.dart';

class ScoreBoard extends StatelessWidget {
  final List<Player> players;

  const ScoreBoard({super.key, required this.players});

  /// Texte correspondant au rang du score
  /// - 1 : A
  /// - 11 : V
  /// - 12 : C
  /// - 13 : K
  /// - Autres : valeur numérique
  /// Lance une exception si le score est invalide (>13)
  /// Prends en paramètre [score] : le score du joueur
  /// Retourne le texte du rang
  String _rankText(int score) {
    if (score > 13) throw Exception("Score invalide: $score");
    if (score == 13) return "K"; // Roi
    if (score == 12) return "C"; // Cavalier
    if (score == 11) return "V"; // Valet
    if (score == 1)  return "A"; // As
    return score.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeService>(context).isDarkMode(context);
    return Container(
      color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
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

                  /*
                  // ancienne gestion des scores avec cartes => Trop gros dans l'affichage / UX pas ouf
                  Container(
                    width: 50,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: player.score <= 0
                            ? Colors.red
                            : (player.isHuman ? Colors.purple : Colors.grey),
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
                          : AppThemes.primaryColor.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      rankText,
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
