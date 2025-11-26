import 'package:flutter/material.dart' hide Card;
import '../models/card.dart';
import '../models/player.dart';
import '../widgets/playing_card_view.dart';

/// Widget affichant la zone de jeu avec les cartes jouées dans le pli actuel
class GamePlayWidget extends StatelessWidget {
  final int currentTrick;
  final int cardsPerRound;
  final List<Card> currentTrickCards;
  final List<int> currentTrickPlayerIndices;
  final List<Player> players;
  final bool isDark;

  const GamePlayWidget({
    super.key,
    required this.currentTrick,
    required this.cardsPerRound,
    required this.currentTrickCards,
    required this.currentTrickPlayerIndices,
    required this.players,
    required this.isDark,
  });

  /// Construit l'effet de glow pour la carte Excuse selon sa valeur choisie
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

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Pli ${currentTrick + 1}/$cardsPerRound',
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
            children: currentTrickCards.asMap().entries.map((entry) {
              int idx = entry.key;
              Card card = entry.value;
              int playerIdx = currentTrickPlayerIndices[idx];

              return Column(
                children: [
                  Text(
                    players[playerIdx].name,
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
}
