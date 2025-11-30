import 'dart:math';
import 'ai_strategy.dart';
import '../card.dart';
import '../player.dart';
import '../game_state.dart';
import '../../constants/ai_strategy_constants.dart';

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
        estimate =
            (maxVisibleTrump >=
                AIStrategyConstants.blindRoundHighTrumpThreshold)
            ? 0
            : 1;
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
      if (trump.value >= AIStrategyConstants.veryStrongTrumpThreshold) {
        strength += AIStrategyConstants.veryStrongTrumpWeight;
      } else if (trump.value >= AIStrategyConstants.strongTrumpThreshold) {
        strength += AIStrategyConstants.strongTrumpWeight;
      } else if (trump.value >= AIStrategyConstants.mediumTrumpThreshold) {
        strength += AIStrategyConstants.mediumTrumpWeight;
      } else {
        strength += AIStrategyConstants.weakTrumpWeight;
      }
    }

    // Bonus pour la présence de l'Excuse (très flexible).
    if (hasExcuse) strength += AIStrategyConstants.excuseBonusWeight;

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
          int idx =
              (trumps.length * AIStrategyConstants.defensiveCardPositionRatio)
                  .round()
                  .clamp(0, trumps.length - 1);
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
        if (currentWinner.value < 22) {
          return 22; // Jouer Excuse=22 pour gagner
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

  // Historique par tour de la présence de l'Excuse.
  Map<int, bool> excusePlayedByRound = {};

  // Cache des probabilités de victoire pour éviter les recalculs
  final Map<String, double> _winProbabilityCache = {};

  // Compteur de plis pour détecter les changements et invalider le cache
  int _lastTrickCount = -1;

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
        expectedTricks = (sumBids == 0)
            ? AIStrategyConstants.firstToPlayNoBidsProbability
            : AIStrategyConstants.firstToPlayWithBidsProbability;
      } else if (visibleTrumps.length == 1 && visibleExcuse) {
        // L'IA a 1 atout - calcul probabiliste pour chaque atout possible
        int visibleTrumpValue = visibleTrumps[0].value;
        Set<int> possibleTrumps = Set.from(List.generate(21, (i) => i + 1));
        possibleTrumps.remove(visibleTrumpValue);

        double totalProb = 0.0;
        for (int trumpValue in possibleTrumps) {
          if (trumpValue > visibleTrumpValue) {
            totalProb += AIStrategyConstants.firstToPlayNoBidsProbability;
          }
          totalProb += AIStrategyConstants
              .neutralProbability; // Contre Excuse (50/50 pour 0 ou 22)
        }

        expectedTricks = totalProb / (possibleTrumps.length * 2);
        expectedTricks =
            (expectedTricks >= AIStrategyConstants.blindRoundPlayThreshold)
            ? AIStrategyConstants.firstToPlayNoBidsProbability
            : 0.0;
      } else {
        expectedTricks = AIStrategyConstants.neutralProbability;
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
    if (hasExcuse) expectedTricks += AIStrategyConstants.excuseBonusWeight;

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
          int idx =
              (trumps.length * AIStrategyConstants.aggressiveCardPositionRatio)
                  .round()
                  .clamp(0, trumps.length - 1);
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

  /// Invalide le cache si le pli actuel a changé
  void _invalidateCacheIfNeeded(GameState gameState) {
    int currentTrickCount = gameState.currentTrickCards.length;
    if (currentTrickCount != _lastTrickCount) {
      _winProbabilityCache.clear();
      _lastTrickCount = currentTrickCount;
    }
  }

  /// Génère une clé unique pour le cache basée sur les paramètres
  String _getCacheKey(int trumpValue, int trumpsInHand) {
    return '$trumpValue-$trumpsInHand-${playedTrumps.length}';
  }

  // Calcule la probabilité que l'atout "trumpValue" gagne un pli.
  double _calculateWinProbability(
    int trumpValue,
    int trumpsInHand,
    GameState gameState,
  ) {
    // Invalide le cache si nécessaire
    _invalidateCacheIfNeeded(gameState);

    // Vérifie si le résultat est déjà en cache
    String cacheKey = _getCacheKey(trumpValue, trumpsInHand);
    if (_winProbabilityCache.containsKey(cacheKey)) {
      return _winProbabilityCache[cacheKey]!;
    }

    // Calcul de la probabilité
    // Atouts plus forts restants (non joués)
    int strongerTrumpsRemaining = _countStrongerTrumpsRemaining(trumpValue);

    if (strongerTrumpsRemaining == 0) {
      return AIStrategyConstants.veryHighProbability; // Victoire quasi-assurée
    }

    int players = gameState.numberOfPlayers;
    int opponentsCount = players - 1;

    // Total d'atouts encore en jeu (hors main du joueur)
    const int totalTrumps = 21;
    int trumpsInOpponentsHands =
        totalTrumps - playedTrumps.length - trumpsInHand;

    if (trumpsInOpponentsHands <= 0) {
      return AIStrategyConstants.veryHighProbability;
    }

    // Probabilité de base : fraction d'atouts forts parmi tous les atouts en jeu
    double baseProbStronger =
        strongerTrumpsRemaining / trumpsInOpponentsHands.toDouble();

    // Ajustement selon le nombre d'adversaires
    double probOneOpponentHasStronger =
        baseProbStronger *
        (opponentsCount / 2.0).clamp(
          AIStrategyConstants.opponentProbabilityClampMin,
          AIStrategyConstants.opponentProbabilityClampMax,
        );
    probOneOpponentHasStronger = probOneOpponentHasStronger.clamp(
      0.0,
      AIStrategyConstants.veryHighProbability,
    );

    // Probabilité qu'aucun adversaire n'ait d'atout fort
    double probNoOpponentHasStronger = pow(
      1.0 - probOneOpponentHasStronger,
      opponentsCount,
    ).toDouble();

    double winProbability = probNoOpponentHasStronger;

    // Bonus pour contrôle
    if (trumpsInHand >= AIStrategyConstants.richTrumpsHandThreshold) {
      winProbability += AIStrategyConstants.fourOrMoreTrumpsBonus;
    } else if (trumpsInHand >=
        AIStrategyConstants.moderateTrumpsHandThreshold) {
      winProbability += AIStrategyConstants.threeTrumpsBonus;
    }

    // Bonus pour atouts forts
    if (trumpValue >= AIStrategyConstants.veryHighTrumpThreshold) {
      winProbability += AIStrategyConstants.veryHighTrumpBonus;
    } else if (trumpValue >= AIStrategyConstants.highTrumpThreshold) {
      winProbability += AIStrategyConstants.highTrumpBonus;
    } else if (trumpValue >= AIStrategyConstants.fairlyHighTrumpThreshold) {
      winProbability += AIStrategyConstants.fairlyHighTrumpBonus;
    }

    // Malus pour atouts faibles
    if (trumpValue <= AIStrategyConstants.veryLowTrumpValue) {
      winProbability -= AIStrategyConstants.veryLowTrumpPenalty;
    } else if (trumpValue <= AIStrategyConstants.lowTrumpValue) {
      winProbability -= AIStrategyConstants.lowTrumpPenalty;
    }

    double result = winProbability.clamp(
      AIStrategyConstants.minimumWinProbability,
      AIStrategyConstants.veryHighProbability,
    );

    // Met en cache le résultat pour les futurs appels
    _winProbabilityCache[cacheKey] = result;

    return result;
  }
}
