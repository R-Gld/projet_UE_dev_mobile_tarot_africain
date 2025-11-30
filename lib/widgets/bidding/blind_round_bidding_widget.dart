import 'package:flutter/material.dart' hide Card;
import '../../models/card.dart';
import '../../models/player.dart';
import 'blind_round_preview_widget.dart';
import '../../themes/app_themes.dart';
import '../../constants/game_constants.dart';

/// Widget composite pour le tour à l'aveugle
/// Affiche les cartes adverses + liste compacte des annonces pendant biddingPhase
class BlindRoundBiddingWidget extends StatelessWidget {
  final List<Player> opponents;
  final List<Player> allPlayers;
  final bool isDark;
  final List<Card> currentTrickCards;
  final List<int> currentTrickPlayerIndices;
  final int currentTrick;
  final int cardsPerRound;
  final bool biddingPhase;
  final int biddingPlayerIndex;

  /// TODO Check on apple IOS / blind round is not responsive (playing_card_view is under this)
  const BlindRoundBiddingWidget({
    super.key,
    required this.opponents,
    required this.allPlayers,
    required this.isDark,
    required this.currentTrickCards,
    required this.currentTrickPlayerIndices,
    required this.currentTrick,
    required this.cardsPerRound,
    required this.biddingPhase,
    required this.biddingPlayerIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Liste compacte des annonces (seulement pendant biddingPhase)
        if (biddingPhase) _buildCompactBiddingList(),

        // Cartes adverses + pli actuel
        Expanded(
          child: BlindRoundPreviewWidget(
            opponents: opponents,
            isDark: isDark,
            currentTrickCards: currentTrickCards,
            currentTrickPlayerIndices: currentTrickPlayerIndices,
            allPlayers: allPlayers,
            currentTrick: currentTrick,
            cardsPerRound: cardsPerRound,
          ),
        ),
      ],
    );
  }

  /// Construit une liste compacte horizontale des annonces
  /// Style similaire à ScoreBoard mais pour les annonces
  Widget _buildCompactBiddingList() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: GameConstants.spacingSmall,
        vertical: GameConstants.spacingSmall,
      ),
      decoration: BoxDecoration(
        color: (isDark ? Colors.purple.shade800 : Colors.purple.shade100)
            .withAlpha(179),
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.white24 : Colors.black26,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: allPlayers.asMap().entries.map((entry) {
          int idx = entry.key;
          Player player = entry.value;
          bool isCurrentBidder = idx == biddingPlayerIndex;

          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  player.name,
                  style: TextStyle(
                    fontSize: GameConstants.fontSizeSmall,
                    fontWeight: isCurrentBidder
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isCurrentBidder
                        ? AppThemes.primaryColor
                        : (isDark ? Colors.white : Colors.black),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: GameConstants.spacingXSmall),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrentBidder
                        ? AppThemes.primaryColor.shade300
                        : (isDark
                              ? Colors.grey.shade700
                              : Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${player.currentBid ?? "..."}',
                    style: const TextStyle(
                      fontSize: GameConstants.fontSizeMedium,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
