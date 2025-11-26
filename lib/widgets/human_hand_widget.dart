import 'package:flutter/material.dart' hide Card;
import '../models/player.dart';
import '../models/card.dart';
import '../themes/app_themes.dart';
import '../widgets/playing_card_view.dart';

/// Widget affichant la main du joueur humain et permettant la sélection de cartes
class HumanHandWidget extends StatelessWidget {
  final Player human;
  final bool biddingPhase;
  final bool waitingForHumanPlay;
  final Card? selectedCard;
  final bool isDark;
  final ValueChanged<Card> onCardTapped;
  final VoidCallback onPlaySelectedCard;

  const HumanHandWidget({
    super.key,
    required this.human,
    required this.biddingPhase,
    required this.waitingForHumanPlay,
    required this.selectedCard,
    required this.isDark,
    required this.onCardTapped,
    required this.onPlaySelectedCard,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: waitingForHumanPlay
          ? (isDark
              ? AppThemes.primaryColor.shade800
              : AppThemes.primaryColor.shade300)
          : (isDark
              ? AppThemes.primaryColor.shade900
              : AppThemes.primaryColor.shade200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!biddingPhase)
            Text(
              'Votre annonce: ${human.currentBid ?? "?"} - Plis: ${human.tricksWon}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          if (!biddingPhase) const SizedBox(height: 8),
          SizedBox(
            height: 118,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: human.hand.map((card) {
                  bool isSelected = card == selectedCard;

                  return GestureDetector(
                    onTap: () => onCardTapped(card),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: isSelected ? 0 : 10,
                      ),
                      decoration: BoxDecoration(
                        border: isSelected
                            ? Border.all(
                                color: AppThemes.primaryColor, width: 3)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: PlayingCardView(
                        card: card,
                        width: 70,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          if (!biddingPhase) const SizedBox(height: 8),
          if (!biddingPhase)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: (waitingForHumanPlay && selectedCard != null) ? 1.0 : 0.0,
              child: IgnorePointer(
                ignoring: !(waitingForHumanPlay && selectedCard != null),
                child: ElevatedButton.icon(
                  onPressed: onPlaySelectedCard,
                  icon: const Icon(Icons.play_arrow, size: 20),
                  label: const Text('Jouer la carte',
                      style: TextStyle(fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemes.primaryColor,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    minimumSize: const Size(0, 40),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
