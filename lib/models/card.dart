enum CardSuit {
  hearts,    // Coeurs ♥
  diamonds,  // Carreaux ♦
  clubs,     // Trèfles ♣
  spades     // Piques ♠
}

// Classe abstraite de base pour toutes les cartes
abstract class Card {
  // Indique si c'est un atout (surpasse les cartes ordinaires)
  bool get isTrump;

  // Indique si c'est l'Excuse (joker spécial)
  bool get isFool;

  // Chemin vers l'image de la carte (inspiré de lib/cards/card.dart)
  String get imagePath;

  // Chemin vers l'image du dos de carte (commun à toutes les cartes)
  String get backImagePath => 'assets/images/cards/CaJ-TaroTv1-Dos.png';

  // Compare deux cartes pour déterminer laquelle gagne
  int compareTo(Card other, {CardSuit? leadSuit});

  // Nom d'affichage de la carte
  String get displayName;
}

// Carte ordinaire (2 à As dans les 4 couleurs)
class OrdinaryCard extends Card {
  final CardSuit suit;
  final int rank; // 2 à 14 (As = 14)

  OrdinaryCard(this.suit, this.rank);

  @override
  bool get isTrump => false;

  @override
  bool get isFool => false;

  @override
  String get imagePath {
    // Format inspiré de lib/cards/ordinary_card.dart
    String colorLetter = switch(suit) {
      CardSuit.hearts => 'C',    // Coeur
      CardSuit.diamonds => 'K',  // Carreau
      CardSuit.clubs => 'T',     // Trèfle
      CardSuit.spades => 'P',    // Pique
    };

    String valueLetter = switch(rank) {
      14 => 'A',  // As
      11 => 'V',  // Valet
      12 => 'C',  // Cavalier (correspond à Dame dans le tarot)
      13 => 'R',  // Roi
      _ => rank.toString(),
    };

    return 'assets/images/cards/CaJ-TaroTv1-$valueLetter$colorLetter.png';
  }

  @override
  int compareTo(Card other, {CardSuit? leadSuit}) {
    if (other.isFool) return 1;
    if (other.isTrump) return -1;

    if (other is OrdinaryCard) {
      if (leadSuit != null && suit != leadSuit) return -1;
      if (leadSuit != null && other.suit != leadSuit) return 1;

      if (suit == other.suit) {
        return rank.compareTo(other.rank);
      }

      return suit == leadSuit ? 1 : -1;
    }

    return -1;
  }

  @override
  String get displayName {
    String rankName = rank == 14 ? 'As' :
    rank == 11 ? 'Valet' :
    rank == 12 ? 'Cavalier' :
    rank == 13 ? 'Roi' :
    rank.toString();
    String suitSymbol = suit == CardSuit.hearts ? '♥' :
    suit == CardSuit.diamonds ? '♦' :
    suit == CardSuit.clubs ? '♣' : '♠';
    return '$rankName$suitSymbol';
  }
}


class TrumpCard extends Card {
  final int value; // 1 à 21

  TrumpCard(this.value);

  @override
  bool get isTrump => true;

  @override
  bool get isFool => false;

  @override
  String get imagePath {
    // Format inspiré de lib/cards/trump_card.dart
    return 'assets/images/cards/CaJ-TaroTv1-${value}AT.png';
  }

  @override
  int compareTo(Card other, {CardSuit? leadSuit}) {
    if (other.isFool) {
      // Comparer avec la valeur de l'Excuse (0 ou 22)
      if (other is FoolCard && other.chosenValue != null) {
        return value.compareTo(other.chosenValue!);
      }
      return 1; // Par défaut, l'atout gagne si l'Excuse n'a pas de valeur
    }
    if (!other.isTrump) return 1;

    if (other is TrumpCard) {
      return value.compareTo(other.value);
    }

    return 1;
  }

  @override
  String get displayName => 'Atout $value';
}

// L'Excuse (joker spécial avec choix de valeur 0 ou 22)
class FoolCard extends Card {
  int? chosenValue; // null = pas encore choisi, 0 = faible, 22 = fort

  FoolCard({this.chosenValue});

  @override
  bool get isTrump => false;

  @override
  bool get isFool => true;

  @override
  String get imagePath {
    // Format inspiré de lib/cards/fool_card.dart
    return 'assets/images/cards/CaJ-TaroTv1-Exc.png';
  }

  @override
  int compareTo(Card other, {CardSuit? leadSuit}) {
    // Si la valeur n'est pas encore choisie, l'Excuse perd par défaut
    if (chosenValue == null) return -1;

    // Si l'Excuse vaut 0, elle perd toujours
    if (chosenValue == 0) return -1;

    // Si l'Excuse vaut 22, elle gagne toujours
    if (chosenValue == 22) return 1;

    return -1;
  }

  @override
  String get displayName {
    if (chosenValue == null) return 'Excuse';
    return 'Excuse ($chosenValue)';
  }

  // Réinitialise la valeur de l'Excuse
  void resetValue() {
    chosenValue = null;
  }

  // Définit la valeur de l'Excuse
  void setValue(int value) {
    assert(value == 0 || value == 22, 'La valeur doit être 0 ou 22');
    chosenValue = value;
  }
}