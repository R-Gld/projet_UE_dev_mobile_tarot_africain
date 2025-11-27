import 'package:flutter_test/flutter_test.dart';
import 'package:projet_dev_mobile/models/game_state.dart';
import 'package:projet_dev_mobile/models/player.dart';
import 'package:projet_dev_mobile/models/card.dart';
import 'package:projet_dev_mobile/constants/game_constants.dart';
import 'package:flutter/services.dart';

void main() {
  group('GameState - Initialization', () {
    test('initialise correctement avec 3 joueurs', () {
      final game = GameState(numberOfPlayers: 3, initialLives: 10);

      expect(game.numberOfPlayers, 3);
      expect(game.players.length, 3);
      expect(game.initialLives, 10);
      expect(game.players.every((p) => p.score == 10), isTrue);
    });

    test('initialise correctement avec 4 joueurs', () {
      final game = GameState(numberOfPlayers: 4, initialLives: 13);

      expect(game.numberOfPlayers, 4);
      expect(game.players.length, 4);
      expect(game.players.every((p) => p.score == 13), isTrue);
    });

    test('le premier joueur est toujours humain', () {
      final game = GameState(numberOfPlayers: 3);

      expect(game.players[0].isHuman, isTrue);
      expect(game.players[0].name, GameConstants.humanPlayerName);
    });

    test('les autres joueurs sont des IA avec des noms uniques', () {
      final game = GameState(numberOfPlayers: 4);

      // Vérifie que les joueurs 1-3 sont des IA
      for (int i = 1; i < 4; i++) {
        expect(game.players[i].isHuman, isFalse);
      }

      // Vérifie que tous les noms sont uniques
      final names = game.players.map((p) => p.name).toList();
      final uniqueNames = names.toSet();
      expect(names.length, uniqueNames.length);
    });

    test('initialise le deck avec 22 cartes (21 atouts + 1 excuse)', () {
      final game = GameState(numberOfPlayers: 3);

      expect(game.deck.length, GameConstants.totalCards);

      // Compte les atouts
      final trumpCards = game.deck.whereType<TrumpCard>().toList();
      expect(trumpCards.length, GameConstants.totalTrumpCards);

      // Compte les excuses
      final foolCards = game.deck.whereType<FoolCard>().toList();
      expect(foolCards.length, 1);
    });

    test('utilise les vies par défaut si non spécifié', () {
      final game = GameState(numberOfPlayers: 3);

      expect(game.initialLives, GameConstants.defaultLives);
      expect(
        game.players.every((p) => p.score == GameConstants.defaultLives),
        isTrue,
      );
    });
  });

  group('GameState - Distribution des cartes', () {
    test('distribue le bon nombre de cartes par tour', () {
      final game = GameState(numberOfPlayers: 3);

      // Tour 1: 5 cartes
      expect(game.currentRound, 1);
      expect(game.getCardsPerRound(), 5);

      // Tour 2: 4 cartes
      game.nextRound();
      expect(game.currentRound, 2);
      expect(game.getCardsPerRound(), 4);

      // Tour 3: 3 cartes
      game.nextRound();
      expect(game.currentRound, 3);
      expect(game.getCardsPerRound(), 3);

      // Tour 4: 2 cartes
      game.nextRound();
      expect(game.currentRound, 4);
      expect(game.getCardsPerRound(), 2);

      // Tour 5: 1 carte
      game.nextRound();
      expect(game.currentRound, 5);
      expect(game.getCardsPerRound(), 1);
    });

    test('dealCards distribue les cartes correctement', () {
      final game = GameState(numberOfPlayers: 3);
      game.dealCards();

      final cardsPerPlayer = game.getCardsPerRound();

      // Chaque joueur devrait avoir le bon nombre de cartes
      for (var player in game.players) {
        expect(player.hand.length, cardsPerPlayer);
      }
    });

    test('les mains sont triées après distribution', () {
      final game = GameState(numberOfPlayers: 3);
      game.dealCards();

      for (var player in game.players) {
        final hand = player.hand;
        // Vérifie que la main est triée
        for (int i = 0; i < hand.length - 1; i++) {
          expect(
            hand[i].compareTo(hand[i + 1]) <= 0,
            isTrue,
            reason: 'La main devrait être triée',
          );
        }
      }
    });

    test('isLastRound est vrai au tour 5', () {
      final game = GameState(numberOfPlayers: 3);

      expect(game.isLastRound, isFalse);

      // Avance jusqu'au tour 5
      for (int i = 1; i < 5; i++) {
        game.nextRound();
      }

      expect(game.currentRound, 5);
      game.dealCards();
      expect(game.isLastRound, isTrue);
    });
  });

  group('GameState - Gestion des plis', () {
    test('playCard ajoute une carte au pli courant', () {
      final game = GameState(numberOfPlayers: 3);
      game.dealCards();

      // Utilise un joueur IA pour éviter l'appel à SoundService
      final player = game.players[1]; // Joueur IA
      // Utilise une carte qui n'est pas l'Excuse pour éviter de devoir définir sa valeur
      final card = player.hand.firstWhere((c) => !c.isFool);
      final initialHandSize = player.hand.length;

      game.playCard(player, card);

      expect(player.hand.length, initialHandSize - 1);
      expect(game.currentTrickCards.contains(card), isTrue);
      expect(game.currentTrickPlayerIndices.contains(1), isTrue);
    });

    test('completeTrick détermine le gagnant correctement', () {
      final game = GameState(numberOfPlayers: 3);
      game.dealCards();

      // Simule un pli: on force des cartes spécifiques
      game.currentTrickCards = [TrumpCard(5), TrumpCard(15), TrumpCard(10)];
      game.currentTrickPlayerIndices = [0, 1, 2];

      // Avant completeTrick
      expect(game.players[1].tricksWon, 0);

      game.completeTrick();

      // Le joueur 1 avec l'atout 15 devrait gagner
      expect(game.players[1].tricksWon, 1);
      expect(game.currentTrickCards.isEmpty, isTrue);
      expect(game.currentTrickPlayerIndices.isEmpty, isTrue);
      expect(game.currentTrick, 1);
    });
  });

  group('GameState - Calcul des scores', () {
    test('updateScores calcule correctement les scores', () {
      final game = GameState(numberOfPlayers: 3, initialLives: 10);
      game.dealCards();

      // Simule des annonces
      game.players[0].currentBid = 2;
      game.players[1].currentBid = 1;
      game.players[2].currentBid = 2;

      // Simule des plis gagnés
      game.players[0].tricksWon = 2; // Exact
      game.players[1].tricksWon = 0; // Raté de 1
      game.players[2].tricksWon = 3; // Dépassé de 1

      final initialScores = game.players.map((p) => p.score).toList();

      game.updateScores();

      // Joueur 0: bid exact -> pas de changement (le score reste le même)
      expect(game.players[0].score, initialScores[0]);

      // Joueur 1: raté de 1 -> perd 1 point
      expect(game.players[1].score, initialScores[1] - 1);

      // Joueur 2: dépassé de 1 -> perd 1 point
      expect(game.players[2].score, initialScores[2] - 1);
    });

    test('le score peut devenir négatif si le joueur rate son annonce', () {
      final game = GameState(numberOfPlayers: 3, initialLives: 1);
      game.dealCards();

      game.players[0].currentBid = 2;
      game.players[0].tricksWon = 0; // Raté de 2

      game.updateScores();

      // Le score peut être négatif (différence de 2 points)
      expect(game.players[0].score, lessThan(1));
    });
  });

  group('GameState - Fin de partie', () {
    test('evaluateGameEnd détecte la fin quand un joueur atteint 0 vies', () {
      final game = GameState(numberOfPlayers: 3, initialLives: 1);

      expect(game.gameOver, isFalse);
      expect(game.winner, isNull);

      // Force un joueur à 0 vies
      game.players[0].score = 0;
      game.players[1].score = 5;
      game.players[2].score = 3;

      game.evaluateGameEnd();

      expect(game.gameOver, isTrue);
      expect(game.winner, isNotNull);
      expect(game.winner, game.players[1]); // Le joueur avec le plus de points
    });

    test('le gagnant est le joueur avec le score le plus élevé', () {
      final game = GameState(numberOfPlayers: 4);

      game.players[0].score = 5;
      game.players[1].score = 12;
      game.players[2].score = 8;
      game.players[3].score = 0; // Déclenche la fin

      game.evaluateGameEnd();

      expect(game.gameOver, isTrue);
      expect(game.winner, game.players[1]);
      expect(game.winner!.score, 12);
    });

    test('en cas d\'égalité, un joueur avec le score max gagne', () {
      final game = GameState(numberOfPlayers: 3);

      game.players[0].score = 10;
      game.players[1].score = 10;
      game.players[2].score = 0;

      game.evaluateGameEnd();

      expect(game.gameOver, isTrue);
      expect(game.winner, isNotNull);
      expect(game.winner!.score, 10);
    });
  });

  group('GameState - Réinitialisation des tours', () {
    test('nextRound incrémente le tour et réinitialise le pli', () {
      final game = GameState(numberOfPlayers: 3);

      expect(game.currentRound, 1);
      expect(game.currentTrick, 0);

      game.currentTrick = 3; // Simule quelques plis

      game.nextRound();

      expect(game.currentRound, 2);
      expect(game.currentTrick, 0);
    });

    test('Player.resetForRound réinitialise les stats du joueur', () {
      final game = GameState(numberOfPlayers: 3);
      final player = game.players[0];

      player.currentBid = 3;
      player.tricksWon = 2;
      player.hand.add(TrumpCard(5));

      player.resetForRound();

      expect(player.currentBid, isNull);
      expect(player.tricksWon, 0);
      expect(player.hand.isEmpty, isTrue);
    });
  });

  group('GameState - Cas limites', () {
    test('gère correctement une partie complète de 5 tours', () {
      final game = GameState(numberOfPlayers: 3);

      for (int round = 1; round <= GameConstants.totalRounds; round++) {
        expect(game.currentRound, round);
        game.dealCards();

        final expectedCards = 6 - round;
        expect(game.getCardsPerRound(), expectedCards);

        if (round < GameConstants.totalRounds) {
          game.nextRound();
        }
      }

      expect(game.currentRound, GameConstants.totalRounds);
    });

    test('le deck est bien mélangé (pas toujours le même ordre)', () {
      final game1 = GameState(numberOfPlayers: 3);
      final game2 = GameState(numberOfPlayers: 3);

      // Compare les 5 premières cartes
      bool identical = true;
      for (int i = 0; i < 5; i++) {
        if (game1.deck[i].runtimeType != game2.deck[i].runtimeType) {
          identical = false;
          break;
        }
        if (game1.deck[i] is TrumpCard && game2.deck[i] is TrumpCard) {
          if ((game1.deck[i] as TrumpCard).value !=
              (game2.deck[i] as TrumpCard).value) {
            identical = false;
            break;
          }
        }
      }

      // Il est très probable que les decks soient différents
      // (probabilité ~ 1 - (1/22)^5 ≈ 99.999%)
      expect(
        identical,
        isFalse,
        reason: 'Les decks devraient être mélangés différemment',
      );
    });
  });
}
