import 'package:flutter/material.dart' hide Card;
import '../../models/card.dart';
import '../../models/player.dart';
import 'playing_card_view.dart';
import '../../constants/game_constants.dart';
import '../../constants/app_strings.dart';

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
              ? Colors.green.withAlpha(GameConstants.excuseGlowAlpha)
              : Colors.red.withAlpha(GameConstants.excuseGlowAlpha),
          blurRadius: GameConstants.excuseGlowBlurRadius,
          spreadRadius: GameConstants.excuseGlowSpreadRadius,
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
            AppStrings.trickCounter(currentTrick + 1, cardsPerRound),
            style: TextStyle(
              fontSize: GameConstants.fontSizeXLarge,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: GameConstants.spacingXLarge),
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
                      fontSize: GameConstants.fontSizeSmall,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: GameConstants.spacingXSmall),
                  Container(
                    padding: const EdgeInsets.all(GameConstants.spacingXSmall),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        GameConstants.borderRadiusMedium,
                      ),
                      boxShadow: _buildExcuseGlow(card),
                    ),
                    child: PlayingCardView(
                      card: card,
                      width: GameConstants.cardWidth,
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
