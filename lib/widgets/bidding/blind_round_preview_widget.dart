import 'package:flutter/material.dart' hide Card;
import '../../models/card.dart';
import '../../models/player.dart';
import '../game/playing_card_view.dart';
import '../../constants/game_constants.dart';
import '../../constants/app_strings.dart';

/// Widget affichant les cartes des adversaires pendant le tour à l'aveugle
/// ainsi que les cartes jouées dans le pli actuel
class BlindRoundPreviewWidget extends StatelessWidget {
  final List<Player> opponents;
  final bool isDark;
  final List<Card> currentTrickCards;
  final List<int> currentTrickPlayerIndices;
  final List<Player> allPlayers;
  final int currentTrick;
  final int cardsPerRound;

  /// TODO Check on apple IOS / blind round is not responsive (playing_card_view is under this)
  const BlindRoundPreviewWidget({
    super.key,
    required this.opponents,
    required this.isDark,
    required this.currentTrickCards,
    required this.currentTrickPlayerIndices,
    required this.allPlayers,
    required this.currentTrick,
    required this.cardsPerRound,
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
    return SingleChildScrollView(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: GameConstants.spacingMedium),
            // Titre
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: GameConstants.spacingLarge,
                vertical: GameConstants.spacingSmall,
              ),
              decoration: BoxDecoration(
                color:
                    (isDark ? Colors.purple.shade700 : Colors.purple.shade100)
                        .withAlpha(128),
                borderRadius: BorderRadius.circular(
                  GameConstants.borderRadiusLarge,
                ),
              ),
              child: Text(
                AppStrings.blindRoundTitle,
                style: TextStyle(
                  fontSize: GameConstants.fontSizeLarge,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: GameConstants.spacingMedium),

            // Cartes des adversaires (section supérieure)
            Wrap(
              spacing: GameConstants.spacingLarge,
              runSpacing: GameConstants.spacingMedium,
              alignment: WrapAlignment.center,
              children: opponents.map((opponent) {
                // Récupère la carte de l'adversaire (il n'a qu'une carte au tour à l'aveugle)
                Card? opponentCard = opponent.hand.isNotEmpty
                    ? opponent.hand.first
                    : null;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Nom de l'adversaire
                    Text(
                      opponent.name,
                      style: TextStyle(
                        fontSize: GameConstants.fontSizeMedium,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: GameConstants.spacingSmall),

                    // Carte de l'adversaire avec bordure distinctive
                    Container(
                      padding: const EdgeInsets.all(GameConstants.spacingSmall),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.amber, width: 2),
                        borderRadius: BorderRadius.circular(
                          GameConstants.borderRadiusMedium,
                        ),
                        color:
                            (isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade100)
                                .withAlpha(128),
                      ),
                      child: opponentCard != null
                          ? PlayingCardView(
                              card: opponentCard,
                              width: GameConstants.cardWidth * 1.2,
                            )
                          : Container(
                              width: GameConstants.cardWidth * 1.2,
                              height: GameConstants.cardWidth * 1.2 * 1.4,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(
                                  GameConstants.borderRadiusMedium,
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  AppStrings.noCards,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                    ),
                  ],
                );
              }).toList(),
            ),

            // Séparateur si des cartes ont été jouées
            if (currentTrickCards.isNotEmpty) ...[
              const SizedBox(height: GameConstants.spacingMedium),
              Divider(
                color: isDark ? Colors.white38 : Colors.black38,
                thickness: 1,
                indent: GameConstants.spacingXXLarge,
                endIndent: GameConstants.spacingXXLarge,
              ),
              const SizedBox(height: GameConstants.spacingMedium),

              // Pli actuel (section inférieure - similaire à GamePlayWidget)
              Text(
                AppStrings.trickCounter(currentTrick + 1, cardsPerRound),
                style: TextStyle(
                  fontSize: GameConstants.fontSizeXLarge,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: GameConstants.spacingMedium),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: currentTrickCards.asMap().entries.map((entry) {
                  int idx = entry.key;
                  Card card = entry.value;
                  int playerIdx = currentTrickPlayerIndices[idx];

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        allPlayers[playerIdx].name,
                        style: TextStyle(
                          fontSize: GameConstants.fontSizeSmall,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: GameConstants.spacingXSmall),
                      Container(
                        padding: const EdgeInsets.all(
                          GameConstants.spacingXSmall,
                        ),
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
              const SizedBox(height: GameConstants.spacingMedium),
            ],
          ],
        ),
      ),
    );
  }
}
