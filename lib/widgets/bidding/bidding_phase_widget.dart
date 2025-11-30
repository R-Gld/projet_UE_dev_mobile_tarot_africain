import 'package:flutter/material.dart';
import '../../models/player.dart';
import '../../themes/app_themes.dart';
import '../../constants/game_constants.dart';
import '../../constants/app_strings.dart';

/// Widget affichant la phase d'annonces au centre de l'écran
class BiddingPhaseDisplay extends StatelessWidget {
  final List<Player> players;
  final int biddingPlayerIndex;
  final bool isDark;

  const BiddingPhaseDisplay({
    super.key,
    required this.players,
    required this.biddingPlayerIndex,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            AppStrings.biddingPhaseTitle,
            style: TextStyle(
              fontSize: GameConstants.fontSizeTitle,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: GameConstants.spacingXLarge),
          ...players.asMap().entries.map((entry) {
            int idx = entry.key;
            Player player = entry.value;
            return Padding(
              padding: const EdgeInsets.all(GameConstants.spacingSmall),
              child: Text(
                AppStrings.playerBid(player.name, player.currentBid),
                style: TextStyle(
                  fontSize: GameConstants.fontSizeLarge,
                  fontWeight: idx == biddingPlayerIndex
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: idx == biddingPlayerIndex
                      ? AppThemes.primaryColor
                      : (isDark ? Colors.white70 : Colors.black),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Zone d'annonce interactive pour le joueur humain
/// A comme attribut:
/// - [bids] : liste des annonces actuelles des joueurs
/// - [totalCards] : nombre total de cartes distribuées
/// - [isDark] : indique si le thème sombre est activé
/// - [onBidSelected] : fonction callback appelée avec l'annonce sélectionnée
class BidArea extends StatelessWidget {
  final List<int> bids;
  final int totalCards;
  final bool isDark;
  final Function(int) onBidSelected;

  const BidArea({
    super.key,
    required this.bids,
    required this.totalCards,
    required this.isDark,
    required this.onBidSelected,
  });

  @override
  Widget build(BuildContext context) {
    int sumBids = bids.fold(0, (a, b) => a + b);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(GameConstants.spacingLarge),
      decoration: BoxDecoration(
        color: isDark
            ? AppThemes.primaryColor.shade800
            : AppThemes.primaryColor.shade100,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(77),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.makeYourBid,
            style: TextStyle(
              fontSize: GameConstants.fontSizeLarge,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: GameConstants.spacingSmall),
          Text(
            AppStrings.currentBids(bids),
            style: TextStyle(
              fontSize: GameConstants.fontSizeMedium,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: GameConstants.spacingMedium),
          Wrap(
            spacing: GameConstants.spacingSmall,
            runSpacing: GameConstants.spacingSmall,
            alignment: WrapAlignment.center,
            children: List.generate(totalCards + 1, (index) {
              bool isInvalid = (sumBids + index) == totalCards;
              return ElevatedButton(
                onPressed: isInvalid ? null : () => onBidSelected(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isInvalid
                      ? Colors.grey
                      : AppThemes.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: GameConstants.bidButtonMinSize,
                  padding: const EdgeInsets.all(GameConstants.spacingMedium),
                ),
                child: Text(
                  '$index',
                  style: const TextStyle(
                    fontSize: GameConstants.fontSizeLarge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
