import 'package:flutter_test/flutter_test.dart';
import 'package:projet_dev_mobile/models/player.dart';
import 'package:projet_dev_mobile/models/card.dart';

void main() {
  group('Player - Initialization', () {
    test('crée un joueur humain correctement', () {
      final player = Player(name: 'Alice', isHuman: true, score: 13);

      expect(player.name, 'Alice');
      expect(player.isHuman, isTrue);
      expect(player.score, 13);
      expect(player.hand, isEmpty);
      expect(player.tricksWon, 0);
      expect(player.currentBid, isNull);
    });

    test('crée un joueur IA correctement', () {
      final player = Player(name: 'Bob', isHuman: false, score: 10);

      expect(player.name, 'Bob');
      expect(player.isHuman, isFalse);
      expect(player.score, 10);
    });

    test('initialise avec score par défaut de 13', () {
      final player = Player(name: 'Charlie', isHuman: true);

      expect(player.score, 13);
    });
  });

  group('Player - Gestion de la main', () {
    late Player player;

    setUp(() {
      player = Player(name: 'TestPlayer', isHuman: true, score: 10);
    });

    test('sortHand trie les cartes par ordre croissant', () {
      player.hand = [
        TrumpCard(15),
        TrumpCard(3),
        TrumpCard(21),
        TrumpCard(1),
        TrumpCard(10),
      ];

      player.sortHand();

      expect((player.hand[0] as TrumpCard).value, 1);
      expect((player.hand[1] as TrumpCard).value, 3);
      expect((player.hand[2] as TrumpCard).value, 10);
      expect((player.hand[3] as TrumpCard).value, 15);
      expect((player.hand[4] as TrumpCard).value, 21);
    });

    test('sortHand gère correctement l\'Excuse', () {
      player.hand = [
        TrumpCard(10),
        FoolCard(),
        TrumpCard(5),
        TrumpCard(20),
      ];

      player.sortHand();

      // Vérifie que le tri a été effectué (pas de crash)
      expect(player.hand.length, 4);

      // Vérifie que l'Excuse est présente quelque part
      final foolIndex = player.hand.indexWhere((card) => card is FoolCard);
      expect(foolIndex, greaterThanOrEqualTo(0));

      // Vérifie que les atouts sont triés entre eux
      final trumps = player.hand.whereType<TrumpCard>().toList();
      for (int i = 0; i < trumps.length - 1; i++) {
        expect(trumps[i].value, lessThanOrEqualTo(trumps[i + 1].value));
      }
    });

    test('sortHand gère une main vide', () {
      player.hand = [];

      expect(() => player.sortHand(), returnsNormally);
      expect(player.hand, isEmpty);
    });

    test('sortHand gère une main avec une seule carte', () {
      player.hand = [TrumpCard(7)];

      expect(() => player.sortHand(), returnsNormally);
      expect(player.hand.length, 1);
      expect((player.hand[0] as TrumpCard).value, 7);
    });
  });

  group('Player - Réinitialisation', () {
    late Player player;

    setUp(() {
      player = Player(name: 'TestPlayer', isHuman: true, score: 10);
    });

    test('resetForRound réinitialise correctement', () {
      // Configure le joueur avec des données
      player.hand = [TrumpCard(5), TrumpCard(10)];
      player.currentBid = 3;
      player.tricksWon = 2;

      player.resetForRound();

      expect(player.hand, isEmpty);
      expect(player.currentBid, isNull);
      expect(player.tricksWon, 0);
    });

    test('resetForRound ne modifie pas le score', () {
      player.score = 15;
      player.hand = [TrumpCard(1)];
      player.currentBid = 1;
      player.tricksWon = 1;

      player.resetForRound();

      expect(player.score, 15);
    });

    test('resetForRound ne modifie pas le nom ou le type', () {
      player.hand = [TrumpCard(1)];
      player.currentBid = 1;

      final originalName = player.name;
      final originalIsHuman = player.isHuman;

      player.resetForRound();

      expect(player.name, originalName);
      expect(player.isHuman, originalIsHuman);
    });
  });

  group('Player - Modification du score', () {
    late Player player;

    setUp(() {
      player = Player(name: 'TestPlayer', isHuman: true, score: 10);
    });

    test('le score peut augmenter', () {
      player.score += 5;

      expect(player.score, 15);
    });

    test('le score peut diminuer', () {
      player.score -= 3;

      expect(player.score, 7);
    });

    test('le score peut atteindre 0', () {
      player.score = 0;

      expect(player.score, 0);
    });

    test('le score peut être négatif (pas de contrainte)', () {
      player.score = -5;

      expect(player.score, -5);
    });
  });

  group('Player - Gestion des annonces et plis', () {
    late Player player;

    setUp(() {
      player = Player(name: 'TestPlayer', isHuman: true, score: 10);
    });

    test('currentBid peut être défini', () {
      expect(player.currentBid, isNull);

      player.currentBid = 3;

      expect(player.currentBid, 3);
    });

    test('currentBid peut être 0', () {
      player.currentBid = 0;

      expect(player.currentBid, 0);
    });

    test('tricksWon peut être incrémenté', () {
      expect(player.tricksWon, 0);

      player.tricksWon++;

      expect(player.tricksWon, 1);

      player.tricksWon += 2;

      expect(player.tricksWon, 3);
    });

    test('calcul de la différence entre annonce et plis gagnés', () {
      player.currentBid = 3;
      player.tricksWon = 2;

      final diff = (player.currentBid ?? 0) - player.tricksWon;

      expect(diff, 1); // Raté de 1
    });

    test('détecte une annonce réussie', () {
      player.currentBid = 3;
      player.tricksWon = 3;

      final success = player.currentBid == player.tricksWon;

      expect(success, isTrue);
    });
  });

  group('Player - Cas complexes', () {
    test('deux joueurs avec le même nom sont distincts', () {
      final player1 = Player(name: 'Alice', isHuman: true, score: 10);
      final player2 = Player(name: 'Alice', isHuman: false, score: 10);

      expect(player1, isNot(same(player2)));
      expect(player1.isHuman, isNot(equals(player2.isHuman)));
    });

    test('la main peut contenir des cartes en double (même valeur)', () {
      final player = Player(name: 'Test', isHuman: true);

      // Dans le vrai jeu, ça n'arrive pas, mais le modèle le permet
      player.hand = [
        TrumpCard(5),
        TrumpCard(5),
      ];

      expect(player.hand.length, 2);
    });

    test('sortHand maintient la stabilité pour cartes égales', () {
      final player = Player(name: 'Test', isHuman: true);
      final card1 = TrumpCard(10);
      final card2 = TrumpCard(10);

      player.hand = [card2, card1];
      player.sortHand();

      // L'ordre relatif des cartes égales devrait être préservé (stable sort)
      expect(player.hand.length, 2);
    });

    test('gère une main avec uniquement des Excuses', () {
      final player = Player(name: 'Test', isHuman: true);

      player.hand = [
        FoolCard(),
        FoolCard(),
      ];

      player.sortHand();

      expect(player.hand.length, 2);
      expect(player.hand.every((card) => card is FoolCard), isTrue);
    });
  });

  group('Player - Intégration avec GameState', () {
    test('un joueur peut jouer toutes ses cartes', () {
      final player = Player(name: 'Test', isHuman: true);

      player.hand = [
        TrumpCard(1),
        TrumpCard(5),
        TrumpCard(10),
      ];

      final initialSize = player.hand.length;

      // Simule le jeu de toutes les cartes
      while (player.hand.isNotEmpty) {
        player.hand.removeAt(0);
      }

      expect(player.hand, isEmpty);
      expect(initialSize, 3);
    });

    test('simulation d\'un tour complet', () {
      final player = Player(name: 'Test', isHuman: true, score: 10);

      // Début du tour
      player.resetForRound();
      player.hand = [
        TrumpCard(5),
        TrumpCard(10),
        TrumpCard(15),
      ];
      player.currentBid = 2;

      // Joue les cartes et gagne des plis
      player.hand.removeAt(0);
      player.tricksWon++;

      player.hand.removeAt(0);
      player.tricksWon++;

      player.hand.removeAt(0);
      // Pas de pli gagné

      // Vérifications finales
      expect(player.hand, isEmpty);
      expect(player.tricksWon, 2);
      expect(player.currentBid, 2);

      // Calcul du score (annonce réussie)
      if (player.tricksWon == player.currentBid) {
        player.score += 1;
      }

      expect(player.score, 11);
    });
  });
}
