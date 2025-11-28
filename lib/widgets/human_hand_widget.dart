import 'package:flutter/material.dart' hide Card;
import '../models/player.dart';
import '../models/card.dart';
import '../themes/app_themes.dart';
import '../widgets/playing_card_view.dart';
import '../constants/game_constants.dart';
import '../constants/app_strings.dart';

/// Widget affichant la main du joueur humain et permettant la sélection de cartes
class HumanHandWidget extends StatelessWidget {
  final Player human;
  final bool biddingPhase;
  final bool waitingForHumanPlay;
  final Card? selectedCard;
  final bool isDark;
  final bool isLastRound;
  final bool showingCardsBeforeBid;
  final ValueChanged<Card> onCardTapped;
  final VoidCallback onPlaySelectedCard;

  const HumanHandWidget({
    super.key,
    required this.human,
    required this.biddingPhase,
    required this.waitingForHumanPlay,
    required this.selectedCard,
    required this.isDark,
    this.isLastRound = false,
    this.showingCardsBeforeBid = false,
    required this.onCardTapped,
    required this.onPlaySelectedCard,
  });

  @override
  Widget build(BuildContext context) {
    // Détermine si la carte doit être cachée (dos visible)
    bool shouldHideCard = isLastRound && !showingCardsBeforeBid;

    return Container(
      width: double.infinity,
      color: biddingPhase
          ? (isDark
                ? Colors.grey.shade800
                : Colors.grey.shade300)
          : (waitingForHumanPlay
                ? (isDark
                      ? AppThemes.primaryColor.shade800
                      : AppThemes.primaryColor.shade300)
                : (isDark
                      ? AppThemes.primaryColor.shade900
                      : AppThemes.primaryColor.shade200)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!biddingPhase)
            Text(
              AppStrings.yourBidAndTricks(human.currentBid, human.tricksWon),
              style: TextStyle(
                fontSize: GameConstants.fontSizeRegular,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          if (!biddingPhase && shouldHideCard)
            Text(
              AppStrings.yourHiddenCard,
              style: TextStyle(
                fontSize: GameConstants.fontSizeSmall,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          if (!biddingPhase) const SizedBox(height: GameConstants.spacingSmall),
          SizedBox(
            height: GameConstants.handHeight,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: human.hand.map((card) {
                  bool isSelected = card == selectedCard;

                  return GestureDetector(
                    onTap: () => onCardTapped(card),
                    child: AnimatedContainer(
                      duration: GameConstants.shortAnimationDuration,
                      margin: EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: isSelected ? 0 : 10,
                      ),
                      decoration: BoxDecoration(
                        border: isSelected
                            ? Border.all(
                                color: AppThemes.primaryColor,
                                width: GameConstants.selectedCardBorderWidth,
                              )
                            : null,
                        borderRadius: BorderRadius.circular(
                          GameConstants.borderRadiusMedium,
                        ),
                      ),
                      child: PlayingCardView(
                        card: card,
                        width: GameConstants.cardWidth,
                        showBack: shouldHideCard,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          if (!biddingPhase) const SizedBox(height: GameConstants.spacingSmall),
          if (!biddingPhase)
            AnimatedOpacity(
              duration: GameConstants.shortAnimationDuration,
              opacity: (waitingForHumanPlay && selectedCard != null)
                  ? GameConstants.opacityEnabled
                  : GameConstants.opacityDisabled,
              child: IgnorePointer(
                ignoring: !(waitingForHumanPlay && selectedCard != null),
                child: ElevatedButton.icon(
                  onPressed: onPlaySelectedCard,
                  icon: const Icon(
                    Icons.play_arrow,
                    size: GameConstants.iconSizeSmall,
                  ),
                  label: const Text(
                    AppStrings.playCardButton,
                    style: TextStyle(fontSize: GameConstants.fontSizeRegular),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemes.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: GameConstants.spacingXLarge,
                      vertical: 10,
                    ),
                    minimumSize: GameConstants.playCardButtonMinSize,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
