/// Classe abstraite de base pour toutes les cartes
abstract class Card {
  /// Indique si c'est un atout
  bool get isTrump;

  /// Indique si c'est l'Excuse
  bool get isFool;

  /// Chemin vers l'image de la carte
  String get imagePath;

  /// Chemin vers l'image du dos de carte (commun à toutes les cartes) pas utilisé
  /// actuellement
  String get backImagePath => 'assets/images/cards/CaJ-TaroTv1-Dos.png';

  /// Compare deux cartes pour déterminer laquelle gagne
  /// Retourne un entier:
  /// - positif si cette carte gagne
  /// - négatif si l'autre carte gagne
  /// - zéro si elles sont égales (cas rare)
  /// Prends en paramètre [other] la carte à comparer
  int compareTo(Card other);

  /// Nom d'affichage de la carte
  String get displayName;
}

/// Atout
/// Valeur de 1 à 21
/// Le plus grand atout gagne
class TrumpCard extends Card {
  final int value; // 1 à 21

  TrumpCard(this.value);

  @override
  bool get isTrump => true;

  @override
  bool get isFool => false;

  @override
  String get imagePath => 'assets/images/cards/CaJ-TaroTv1-${value}AT.png';

  @override
  int compareTo(Card other) {
    if (other.isFool) {
      // Comparer avec la valeur de l'Excuse (0 ou 22)
      if (other is FoolCard && other.chosenValue != null) {
        return value.compareTo(other.chosenValue!);
      }
      return 1; // Par défaut, l'atout gagne si l'Excuse n'a pas de valeur choisie mais ça ne devrait pas arriver
    }

    if (!other.isTrump) return 1;
    if (other is TrumpCard) return value.compareTo(other.value);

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
  String get imagePath => 'assets/images/cards/CaJ-TaroTv1-Exc.png';

  /// Compare l'Excuse avec une autre carte
  /// Retourne un entier positif si l'Excuse vaut 22 (gagne toujours)
  /// Retourne un entier négatif si l'Excuse vaut 0 (perd toujours) ou si la valeur n'est pas choisie
  /// Paramètre [other] la carte à comparer, non utilisé ici
  @override
  int compareTo(Card other) {
    if (chosenValue == 0) return -1; // Si l'Excuse vaut 0, elle perd toujours
    if (chosenValue == 22) return 1; // Si l'Excuse vaut 22, elle gagne toujours
    if (chosenValue == null) {
      return -1; // Si la valeur n'est pas choisie, elle perd par défaut
    }
    throw ArgumentError(
      "La valeur de l'Excuse doit être 0 ou 22 (valeur actuelle: '$chosenValue')",
    );
  }

  @override
  String get displayName {
    if (chosenValue == null) return 'Excuse';
    return 'Excuse ($chosenValue)';
  }

  /// Réinitialise la valeur de l'Excuse
  void resetValue() {
    chosenValue = null;
  }

  /// Définit la valeur de l'Excuse
  void setValue(int value) {
    if (value != 0 && value != 22) {
      throw ArgumentError('La valeur doit être 0 ou 22');
    }
    chosenValue = value;
  }
}
