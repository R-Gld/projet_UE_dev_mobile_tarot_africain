enum CardSuit { hearts, diamonds, clubs, spades }

// Classe abstraite de base pour toutes les cartes
abstract class Card {
  // Indique si c'est un atout (surpasse les cartes ordinaires)
  bool get isTrump;

  // Indique si c'est l'Excuse (joker spécial)
  bool get isFool;

  // Chemin vers l'image de la carte
  String get imagePath;

  // Compare deux cartes pour déterminer laquelle gagne
  // Retourne un nombre positif si cette carte gagne, négatif sinon
  int compareTo(Card other, {CardSuit? leadSuit});
}

// Carte ordinaire (2 à As dans les 4 couleurs)
class OrdinaryCard extends Card {
  final CardSuit suit;
  final int rank; // 2 à 14 (As = 14, mais affiché comme 1)

  OrdinaryCard(this.suit, this.rank);

  @override
  bool get isTrump => false;

  @override
  bool get isFool => false;

  @override
  String get imagePath {
    String suitCode = _getSuitCode();
    String rankCode = _getRankCode();
    return 'assets/images/cards/CaJ-TaroTv1-$suitCode$rankCode.png';
  }

  String _getSuitCode() {
    switch (suit) {
      case CardSuit.hearts: return 'Co';
      case CardSuit.diamonds: return 'Ca';
      case CardSuit.clubs: return 'Tr';
      case CardSuit.spades: return 'Pi';
    }
  }

  String _getRankCode() {
    if (rank == 14) return '01'; // As
    if (rank == 11) return 'Va';
    if (rank == 12) return 'Da';
    if (rank == 13) return 'Ro';
    return rank.toString().padLeft(2, '0');
  }

  @override
  int compareTo(Card other, {CardSuit? leadSuit}) {
    // L'Excuse ne gagne jamais
    if (other.isFool) return 1;

    // Un atout bat toujours une carte ordinaire
    if (other.isTrump) return -1;

    if (other is OrdinaryCard) {
      // Seules les cartes de la couleur demandée peuvent gagner
      if (leadSuit != null && suit != leadSuit) return -1;
      if (leadSuit != null && other.suit != leadSuit) return 1;

      // Si même couleur, comparer les rangs
      if (suit == other.suit) {
        return rank.compareTo(other.rank);
      }

      // Cartes de couleurs différentes : celle de la couleur demandée gagne
      return suit == leadSuit ? 1 : -1;
    }

    return -1;
  }

  String get displayName {
    String rankName = rank == 14 ? 'As' :
    rank == 11 ? 'Valet' :
    rank == 12 ? 'Dame' :
    rank == 13 ? 'Roi' :
    rank.toString();
    String suitName = suit == CardSuit.hearts ? '♥' :
    suit == CardSuit.diamonds ? '♦' :
    suit == CardSuit.clubs ? '♣' : '♠';
    return '$rankName$suitName';
  }
}

// Carte atout (1 à 21)
class TrumpCard extends Card {
  final int value; // 1 à 21

  TrumpCard(this.value);

  @override
  bool get isTrump => true;

  @override
  bool get isFool => false;

  @override
  String get imagePath {
    return 'assets/images/cards/CaJ-TaroTv1-At${value.toString().padLeft(2, '0')}.png';
  }

  @override
  int compareTo(Card other, {CardSuit? leadSuit}) {
    // L'Excuse ne gagne jamais
    if (other.isFool) return 1;

    // Atout vs carte ordinaire : atout gagne toujours
    if (!other.isTrump) return 1;

    // Atout vs atout : comparer les valeurs
    if (other is TrumpCard) {
      return value.compareTo(other.value);
    }

    return 1;
  }

  String get displayName => 'Atout $value';
}

// L'Excuse (joker spécial)
class FoolCard extends Card {
  @override
  bool get isTrump => false;

  @override
  bool get isFool => true;

  @override
  String get imagePath {
    return 'assets/images/cards/CaJ-TaroTv1-Excuse.png';
  }

  @override
  int compareTo(Card other, {CardSuit? leadSuit}) {
    // L'Excuse ne gagne jamais
    return -1;
  }

  String get displayName => 'Excuse';
}