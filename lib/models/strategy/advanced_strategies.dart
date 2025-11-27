import 'dart:math';
import 'ai_strategy.dart';
import '../card.dart';
import '../player.dart';
import '../game_state.dart';

// =========================
// ===== HARD STRATEGY =====
// =========================

class HardStrategy extends AIStrategy {
  // Ensemble des valeurs d'atouts déjà jouées dans la partie.
  final Set<int> playedTrumps = {};

  // Indique si l'Excuse (le Fou) a été jouée.
  bool excusePlayed = false;

  @override
  int makeBid(
    Player player,
    int cardsInHand,
    List<int> existingBids,
    int totalCards,
    GameState gameState,
  ) {
    if (gameState.isLastRound) {
      // Blind round : déductions intelligentes
      List<Card> visibleCards = getOpponentCards(player, gameState);
      List<TrumpCard> visibleTrumps = visibleCards
          .whereType<TrumpCard>()
          .toList();
      bool visibleExcuse = visibleCards.any((c) => c.isFool);

      int estimate;

      if (visibleTrumps.length == 2) {
        // L'IA a forcément l'Excuse
        int maxVisibleTrump = visibleTrumps.map((t) => t.value).reduce(max);
        estimate = (maxVisibleTrump >= 15) ? 0 : 1;
      } else if (visibleTrumps.length == 1 && visibleExcuse) {
        // L'IA a 1 atout - calcul moyenne des atouts possibles
        int visibleTrumpValue = visibleTrumps[0].value;
        Set<int> possibleTrumps = Set.from(List.generate(21, (i) => i + 1));
        possibleTrumps.remove(visibleTrumpValue);

        double avgPossibleTrump =
            possibleTrumps.reduce((a, b) => a + b) / possibleTrumps.length;
        estimate = (avgPossibleTrump > visibleTrumpValue) ? 1 : 0;
      } else {
        estimate = random.nextBool() ? 0 : 1;
      }

      int sumBids = existingBids.fold(0, (a, b) => a + b);
      if (sumBids + estimate == totalCards) {
        estimate = (estimate == 0) ? 1 : 0;
      }

      return estimate;
    }

    // Tours normaux : code existant
    // Récupère tous les atouts de la main.
    List<TrumpCard> trumps = player.hand.whereType<TrumpCard>().toList();

    // Vérifie si le joueur possède l'Excuse.
    bool hasExcuse = player.hand.any((c) => c.isFool);

    double strength = 0;

    // Donne un score aux atouts en fonction de leur valeur.
    // Les gros atouts comptent davantage.
    for (var trump in trumps) {
      if (trump.value >= 18) {
        strength += 0.9;
      } else if (trump.value >= 15) {
        strength += 0.7;
      } else if (trump.value >= 10) {
        strength += 0.5;
      } else {
        strength += 0.3;
      }
    }

    // Bonus pour la présence de l'Excuse (très flexible).
    if (hasExcuse) strength += 0.4;

    // Convertit le score en estimation de plis.
    int estimate = strength.round().clamp(0, cardsInHand);

    // Ajustement si le joueur est le dernier à annoncer.
    bool isLastToBid = existingBids.length == gameState.numberOfPlayers - 1;
    if (isLastToBid) {
      int sumBids = existingBids.fold(0, (a, b) => a + b);
      int missingTricks = totalCards - sumBids;

      // Si trop éloigné du total manquant, rapproche son annonce.
      if ((estimate - missingTricks).abs() > 1) {
        estimate = ((estimate + missingTricks) / 2).round();
      }
    }

    // Empêche d'atteindre le total exact des annonces.
    int sumBids = existingBids.fold(0, (a, b) => a + b);
    if (sumBids + estimate == totalCards) {
      if (estimate > 0 && estimate < cardsInHand) {
        // Décalage aléatoire vers +1 ou -1.
        estimate += random.nextBool() ? -1 : 1;
      } else if (estimate > 0) {
        estimate--;
      } else {
        estimate++;
      }
    }

    return estimate.clamp(0, cardsInHand);
  }

  @override
  Card chooseCard(Player player, GameState gameState) {
    List<Card> hand = List.from(player.hand);
    if (hand.isEmpty) return player.hand[0];

    // Met à jour la mémoire des atouts joués.
    _updatePlayedCards(gameState);

    // Trie la main selon la valeur des cartes.
    hand.sort(compareCards);

    // L'IA doit-elle encore gagner des plis ?
    bool needsToWin = player.tricksWon < player.currentBid!;

    // A-t-elle déjà atteint son contrat ?
    bool hasEnough = player.tricksWon >= player.currentBid!;

    // Cas où le joueur ouvre le pli
    if (gameState.currentTrickCards.isEmpty) {
      // S'il doit gagner, il tente un atout de puissance intermédiaire.
      if (needsToWin) {
        List<TrumpCard> trumps = hand.whereType<TrumpCard>().toList();
        if (trumps.isNotEmpty) {
          int idx = (trumps.length * 0.6).round().clamp(0, trumps.length - 1);
          return trumps[idx];
        }
      }

      // Sinon il joue une carte moyenne.
      return hand[hand.length ~/ 2];
    }

    // Récupère le gagnant actuel du pli.
    Card? currentWinner = getCurrentWinningCard(gameState);

    // Compte les atouts plus forts que le gagnant actuel encore possibles.
    int strongerTrumpsRemaining = 0;
    if (currentWinner is TrumpCard) {
      strongerTrumpsRemaining = _countStrongerTrumpsRemaining(
        currentWinner.value,
      );
    }

    // SI le joueur doit gagner :
    if (needsToWin) {
      for (var card in hand) {
        if (canWinTrick(card, gameState)) {
          // Il joue pour gagner seulement si peu d'atouts plus forts restent.
          if (strongerTrumpsRemaining <= 2) {
            return card;
          }
        }
      }
      // Sinon utilise la meilleure carte possible.
      return hand.last;
    }

    // S'il a déjà assez gagné :
    if (hasEnough) {
      // Cherche la carte la plus faible pour perdre.
      return hand.first;
    }

    // Cas par défaut : joue une carte plutôt faible.
    return hand[hand.length ~/ 3];
  }

  @override
  int chooseExcuseValue(Player player, GameState gameState) {
    if (gameState.isLastRound) {
      // Blind round : déductions avec cartes visibles
      List<Card> visibleCards = getOpponentCards(player, gameState);
      List<TrumpCard> visibleTrumps = visibleCards
          .whereType<TrumpCard>()
          .toList();

      if (visibleTrumps.isEmpty) return 22;

      int maxVisibleTrump = visibleTrumps.map((t) => t.value).reduce(max);
      if (maxVisibleTrump < 21) return 22;

      bool needsToWin =
          player.currentBid != null && player.tricksWon < player.currentBid!;
      return needsToWin ? 22 : 0;
    }

    // Tours normaux : code existant
    // Doit-il encore gagner ?
    bool needsToWin =
        player.currentBid != null && player.tricksWon < player.currentBid!;

    Card? currentWinner = getCurrentWinningCard(gameState);

    // Si l'IA doit gagner :
    if (needsToWin) {
      // Elle peut décider de jouer exclusivement 22 (gagner le pli).
      if (currentWinner == null) return 22;

      if (currentWinner is TrumpCard) {
        // Nombre d'atouts supérieurs au 22 déjà joués.
        int strongerPlayed = playedTrumps.where((v) => v > 22).length;

        // Si 22 gagne et qu'aucun 23+ (inexistant) n'est joué.
        if (currentWinner.value < 22) {
          if (strongerPlayed == 0) return 22;
        }
      }
    }

    // Sinon joue l'Excuse à 0 (la perd).
    return 0;
  }

  // Met à jour les cartes mémorisées (atouts joués + Excuse).
  void _updatePlayedCards(GameState gameState) {
    for (var card in gameState.currentTrickCards) {
      if (card is TrumpCard) {
        playedTrumps.add(card.value);
      } else if (card.isFool) {
        excusePlayed = true;
      }
    }
  }

  // Compte combien d’atouts supérieurs à "value" n’ont pas encore été joués.
  int _countStrongerTrumpsRemaining(int value) {
    int total = 0;
    for (int v = value + 1; v <= 21; v++) {
      if (!playedTrumps.contains(v)) total++;
    }
    return total;
  }
}

// =========================
// ===== EXPERT STRATEGY ===
// =========================

class ExpertStrategy extends HardStrategy {
  // Historique par tour des atouts joués.
  Map<int, Set<int>> playedTrumpsByRound = {};

  // Historique par tour de la présence de l’Excuse.
  Map<int, bool> excusePlayedByRound = {};

  @override
  int makeBid(
    Player player,
    int cardsInHand,
    List<int> existingBids,
    int totalCards,
    GameState gameState,
  ) {
    if (gameState.isLastRound) {
      // Blind round : calculs probabilistes avancés
      List<Card> visibleCards = getOpponentCards(player, gameState);
      List<TrumpCard> visibleTrumps = visibleCards
          .whereType<TrumpCard>()
          .toList();
      bool visibleExcuse = visibleCards.any((c) => c.isFool);

      double expectedTricks;

      if (visibleTrumps.length == 2) {
        // L'IA a l'Excuse - calcul probabiliste
        int sumBids = existingBids.fold(0, (a, b) => a + b);
        expectedTricks = (sumBids == 0) ? 1.0 : 0.7;
      } else if (visibleTrumps.length == 1 && visibleExcuse) {
        // L'IA a 1 atout - calcul probabiliste pour chaque atout possible
        int visibleTrumpValue = visibleTrumps[0].value;
        Set<int> possibleTrumps = Set.from(List.generate(21, (i) => i + 1));
        possibleTrumps.remove(visibleTrumpValue);

        double totalProb = 0.0;
        for (int trumpValue in possibleTrumps) {
          if (trumpValue > visibleTrumpValue) totalProb += 1.0;
          totalProb += 0.5; // Contre Excuse (50/50 pour 0 ou 22)
        }

        expectedTricks = totalProb / (possibleTrumps.length * 2);
        expectedTricks = (expectedTricks >= 0.6) ? 1.0 : 0.0;
      } else {
        expectedTricks = 0.5;
      }

      int estimate = expectedTricks.round().clamp(0, cardsInHand);

      int sumBids = existingBids.fold(0, (a, b) => a + b);
      if (sumBids + estimate == totalCards) {
        estimate = (estimate > expectedTricks)
            ? estimate - 1
            : (estimate < cardsInHand)
            ? estimate + 1
            : estimate - 1;
      }

      return estimate;
    }

    // Tours normaux : code existant
    // Liste de tous les atouts en main.
    List<TrumpCard> trumps = player.hand.whereType<TrumpCard>().toList();

    bool hasExcuse = player.hand.any((c) => c.isFool);

    double expectedTricks = 0;

    // Calcule une probabilité de gagner pour chaque atout.
    for (var trump in trumps) {
      double winProb = _calculateWinProbability(
        trump.value,
        trumps.length,
        gameState,
      );
      expectedTricks += winProb;
    }

    // Bonus si Excuse.
    if (hasExcuse) expectedTricks += 0.4;

    // Si dernier joueur, attention au total à ne pas atteindre.
    int position = existingBids.length;
    bool isLastToBid = position == gameState.numberOfPlayers - 1;

    if (isLastToBid) {
      int sumBids = existingBids.fold(0, (a, b) => a + b);
      int gap = totalCards - sumBids;

      // Rapprochement très subtil.
      if (gap.abs() <= 1) {
        expectedTricks = (expectedTricks + gap / 2).clamp(
          0,
          cardsInHand.toDouble(),
        );
      }
    }

    int estimate = expectedTricks.round().clamp(0, cardsInHand);

    // Empêche l'estimation d'atteindre le total exact.
    int sumBids = existingBids.fold(0, (a, b) => a + b);
    if (sumBids + estimate == totalCards) {
      if (estimate > expectedTricks) {
        estimate--;
      } else if (estimate < cardsInHand) {
        estimate++;
      } else {
        estimate--;
      }
    }

    return estimate.clamp(0, cardsInHand);
  }

  @override
  Card chooseCard(Player player, GameState gameState) {
    List<Card> hand = List.from(player.hand);
    if (hand.isEmpty) return player.hand[0];

    // Mise à jour de mémoire héritée de HardStrategy.
    _updatePlayedCards(gameState);

    // Trie cartes faible -> forte.
    hand.sort(compareCards);

    bool needsToWin =
        player.currentBid != null && player.tricksWon < player.currentBid!;
    bool hasEnough =
        player.currentBid != null && player.tricksWon >= player.currentBid!;

    int tricksRemaining = gameState.getCardsPerRound() - gameState.currentTrick;
    int tricksNeeded = needsToWin ? (player.currentBid! - player.tricksWon) : 0;

    // Cas où l’IA ouvre le pli.
    if (gameState.currentTrickCards.isEmpty) {
      // Si elle doit gagner quelques plis et peut se permettre d’en perdre.
      if (needsToWin && tricksNeeded <= tricksRemaining) {
        List<TrumpCard> trumps = hand.whereType<TrumpCard>().toList();
        if (trumps.isNotEmpty) {
          // Cherche un atout qui ne sera probablement pas surcoupé.
          for (int i = trumps.length - 1; i >= 0; i--) {
            int stronger = _countStrongerTrumpsRemaining(trumps[i].value);
            if (stronger <= gameState.numberOfPlayers - 1) {
              return trumps[i];
            }
          }
          // Sinon joue un atout intermédiaire.
          int idx = (trumps.length * 0.65).round().clamp(0, trumps.length - 1);
          return trumps[idx];
        }
      }

      // Si contract atteint -> joue la plus faible.
      if (hasEnough) return hand.first;

      // Sinon joue une carte moyenne.
      return hand[hand.length ~/ 2];
    }

    // Gagnant actuel du pli.
    Card? currentWinner = getCurrentWinningCard(gameState);

    // Nombre de joueurs restants à jouer après l’IA.
    int playersRemaining =
        gameState.numberOfPlayers - gameState.currentTrickCards.length - 1;

    bool currentWinnerIsTrump = currentWinner is TrumpCard;

    // Si l’IA doit absolument gagner :
    if (needsToWin) {
      bool mustWinNow =
          tricksNeeded >= tricksRemaining ||
          (currentWinnerIsTrump && tricksNeeded == tricksRemaining - 1);

      // Dernière chance.
      if (mustWinNow) return hand.last;

      // Cherche une carte qui gagne de manière “safe”.
      for (var card in hand) {
        if (canWinTrick(card, gameState)) {
          if (card is TrumpCard) {
            int stronger = _countStrongerTrumpsRemaining(card.value);

            // Acceptable si peu d’atouts plus forts restent.
            if (stronger <= playersRemaining + 1) {
              return card;
            }
          } else {
            return card;
          }
        }
      }

      return hand.last;
    }

    // Si contrats remplis -> joue pour perdre.
    if (hasEnough) {
      if (currentWinnerIsTrump) {
        // Si on peut perdre sans couper -> joue une couleur.
        for (var card in hand) {
          if (!card.isTrump && !canWinTrick(card, gameState)) {
            return card;
          }
        }
      }

      // Sinon joue la carte la plus faible qui ne gagne pas.
      for (var card in hand) {
        if (!canWinTrick(card, gameState)) return card;
      }

      return hand.first;
    }

    // Sinon joue une carte faible/moyenne sans risque.
    return hand[hand.length ~/ 3];
  }

  // Calcule la probabilité que l'atout "trumpValue" gagne un pli.
  double _calculateWinProbability(
    int trumpValue,
    int trumpsInHand,
    GameState gameState,
  ) {
    // Atouts plus forts restants (non joués)
    int strongerTrumpsRemaining = _countStrongerTrumpsRemaining(trumpValue);

    if (strongerTrumpsRemaining == 0) {
      return 0.95; // Victoire quasi-assurée
    }

    int players = gameState.numberOfPlayers;
    int opponentsCount = players - 1;

    // Total d'atouts encore en jeu (hors main du joueur)
    const int totalTrumps = 21;
    int trumpsInOpponentsHands =
        totalTrumps - playedTrumps.length - trumpsInHand;

    if (trumpsInOpponentsHands <= 0) {
      return 0.95;
    }

    // Probabilité de base : fraction d'atouts forts parmi tous les atouts en jeu
    double baseProbStronger =
        strongerTrumpsRemaining / trumpsInOpponentsHands.toDouble();

    // Ajustement selon le nombre d'adversaires
    double probOneOpponentHasStronger =
        baseProbStronger * (opponentsCount / 2.0).clamp(0.5, 1.5);
    probOneOpponentHasStronger = probOneOpponentHasStronger.clamp(0.0, 0.95);

    // Probabilité qu'aucun adversaire n'ait d'atout fort
    double probNoOpponentHasStronger = pow(
      1.0 - probOneOpponentHasStronger,
      opponentsCount,
    ).toDouble();

    double winProbability = probNoOpponentHasStronger;

    // Bonus pour contrôle
    if (trumpsInHand >= 4) {
      winProbability += 0.10;
    } else if (trumpsInHand >= 3) {
      winProbability += 0.05;
    }

    // Bonus pour atouts forts
    if (trumpValue >= 19) {
      winProbability += 0.15;
    } else if (trumpValue >= 16) {
      winProbability += 0.10;
    } else if (trumpValue >= 13) {
      winProbability += 0.05;
    }

    // Malus pour atouts faibles
    if (trumpValue <= 7) {
      winProbability -= 0.15;
    } else if (trumpValue <= 10) {
      winProbability -= 0.10;
    }

    return winProbability.clamp(0.05, 0.95);
  }
}
