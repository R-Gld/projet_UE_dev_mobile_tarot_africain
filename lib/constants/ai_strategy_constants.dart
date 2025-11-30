/// Constantes utilisées par les stratégies d'IA (Hard et Expert)
class AIStrategyConstants {
  // === SEUILS DE VALEUR D'ATOUTS ===

  /// Seuil pour considérer un atout comme "très fort" (18-21)
  static const int veryStrongTrumpThreshold = 18;

  /// Seuil pour considérer un atout comme "fort" (15-17)
  static const int strongTrumpThreshold = 15;

  /// Seuil pour considérer un atout comme "moyen" (10-14)
  static const int mediumTrumpThreshold = 10;

  /// Seuil pour considérer un atout comme "élevé" au blind round
  static const int blindRoundHighTrumpThreshold = 15;

  /// Seuil pour considérer un atout comme "très élevé" (19-21)
  static const int veryHighTrumpThreshold = 19;

  /// Seuil pour considérer un atout comme "élevé" (16-18)
  static const int highTrumpThreshold = 16;

  /// Seuil pour considérer un atout comme "assez élevé" (13-15)
  static const int fairlyHighTrumpThreshold = 13;

  // === POIDS POUR LE CALCUL DE FORCE DE MAIN ===

  /// Poids d'un atout très fort (≥18) dans l'évaluation de main
  static const double veryStrongTrumpWeight = 0.9;

  /// Poids d'un atout fort (≥15) dans l'évaluation de main
  static const double strongTrumpWeight = 0.7;

  /// Poids d'un atout moyen (≥10) dans l'évaluation de main
  static const double mediumTrumpWeight = 0.5;

  /// Poids d'un atout faible (<10) dans l'évaluation de main
  static const double weakTrumpWeight = 0.3;

  /// Bonus ajouté à la force de main pour la possession de l'Excuse
  static const double excuseBonusWeight = 0.6;

  // === PROBABILITÉS ET SEUILS DE DÉCISION ===

  /// Probabilité de base pour un atout moyen-fort
  static const double baseTrumpProbability = 0.5;

  /// Probabilité très élevée (quasi-certitude)
  static const double veryHighProbability = 0.95;

  /// Probabilité de victoire minimale acceptable
  static const double minimumWinProbability = 0.05;

  /// Seuil de probabilité pour décider de jouer (blind round)
  static const double blindRoundPlayThreshold = 0.6;

  /// Probabilité neutre (50/50)
  static const double neutralProbability = 0.5;

  /// Probabilité attendue quand on est premier à jouer et personne n'a annoncé
  static const double firstToPlayNoBidsProbability = 1.0;

  /// Probabilité attendue quand on est premier à jouer mais des bids existent
  static const double firstToPlayWithBidsProbability = 0.7;

  // === AJUSTEMENTS DE PROBABILITÉ ===

  /// Bonus de probabilité pour 4+ atouts en main
  static const double fourOrMoreTrumpsBonus = 0.10;

  /// Bonus de probabilité pour 3 atouts en main
  static const double threeTrumpsBonus = 0.05;

  /// Bonus de probabilité pour un atout très élevé (≥19)
  static const double veryHighTrumpBonus = 0.15;

  /// Bonus de probabilité pour un atout élevé (≥16)
  static const double highTrumpBonus = 0.10;

  /// Bonus de probabilité pour un atout assez élevé (≥13)
  static const double fairlyHighTrumpBonus = 0.05;

  /// Malus de probabilité pour un atout très faible (≤5)
  static const double veryLowTrumpPenalty = 0.15;

  /// Malus de probabilité pour un atout faible (≤8)
  static const double lowTrumpPenalty = 0.10;

  // === STRATÉGIES DE JEU ===

  /// Position relative dans la main triée pour choisir une carte (mode défensif)
  /// 0.6 = 60% du chemin dans la main triée
  static const double defensiveCardPositionRatio = 0.6;

  /// Position relative pour choisir une carte (mode agressif)
  /// 0.65 = 65% du chemin dans la main triée
  static const double aggressiveCardPositionRatio = 0.65;

  // === LIMITES DE CLAMPING ===

  /// Facteur de clamp minimum pour les probabilités d'adversaires
  static const double opponentProbabilityClampMin = 0.5;

  /// Facteur de clamp maximum pour les probabilités d'adversaires
  static const double opponentProbabilityClampMax = 1.5;

  // === SEUILS MULTIPLES ===

  /// Nombre d'atouts minimum pour considérer une main comme "riche en atouts"
  static const int richTrumpsHandThreshold = 4;

  /// Nombre d'atouts minimum pour un bonus modéré
  static const int moderateTrumpsHandThreshold = 3;

  /// Valeur très faible d'atout (≤5)
  static const int veryLowTrumpValue = 5;

  /// Valeur faible d'atout (≤8)
  static const int lowTrumpValue = 8;
}
