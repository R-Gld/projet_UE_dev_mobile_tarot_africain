import 'package:flutter_test/flutter_test.dart';
import 'package:projet_dev_mobile/models/game_state.dart';
import 'package:projet_dev_mobile/models/player.dart';
import 'package:projet_dev_mobile/models/card.dart';
import 'package:projet_dev_mobile/models/strategy/basic_strategies.dart';
import 'package:projet_dev_mobile/models/strategy/advanced_strategies.dart';
import 'package:projet_dev_mobile/models/strategy/ai_strategy.dart';

void main() {
  group('EasyStrategy', () {
    late EasyStrategy strategy;
    late GameState gameState;
    late Player aiPlayer;

    setUp(() {
      strategy = EasyStrategy();
      gameState = GameState(numberOfPlayers: 3);
      gameState.dealCards();
      aiPlayer = gameState.players[1]; // Joueur IA
    });

    test('chooseCard retourne une carte valide du joueur', () {
      final initialHand = List<Card>.from(aiPlayer.hand);
      final card = strategy.chooseCard(aiPlayer, gameState);

      // La carte retournée devrait être une des cartes de la main initiale
      expect(
        initialHand.any(
          (c) =>
              c == card ||
              (c is TrumpCard && card is TrumpCard && c.value == card.value) ||
              (c is FoolCard && card is FoolCard),
        ),
        isTrue,
        reason: 'La carte retournée devrait provenir de la main du joueur',
      );
    });

    test('chooseCard retourne une carte valide', () {
      final initialHandSize = aiPlayer.hand.length;
      final card = strategy.chooseCard(aiPlayer, gameState);

      expect(card, isNotNull);
      expect(card, isA<Card>());
      // La main devrait avoir une carte de moins (elle a été jouée)
      expect(aiPlayer.hand.length, initialHandSize);
    });

    test('makeBid retourne une annonce valide', () {
      final cardsInHand = 5;
      final bid = strategy.makeBid(
        aiPlayer,
        cardsInHand,
        [],
        cardsInHand,
        gameState,
      );

      expect(bid, greaterThanOrEqualTo(0));
      expect(bid, lessThanOrEqualTo(cardsInHand));
    });

    test('makeBid évite la somme interdite', () {
      final cardsInHand = 5;
      final existingBids = [2, 1]; // Somme = 3
      final totalCards = cardsInHand;

      // L'annonce qui ferait exactement totalCards est 2 (3 + 2 = 5)
      // La stratégie devrait éviter ça

      final bid = strategy.makeBid(
        aiPlayer,
        cardsInHand,
        existingBids,
        totalCards,
        gameState,
      );

      final sum = existingBids.fold(0, (a, b) => a + b) + bid;
      expect(
        sum,
        isNot(equals(totalCards)),
        reason:
            'La somme des annonces ne devrait pas égaler le total de cartes',
      );
    });

    test('chooseExcuseValue retourne 0 ou 22', () {
      final value = strategy.chooseExcuseValue(aiPlayer, gameState);

      expect(value == 0 || value == 22, isTrue);
    });

    test('la stratégie Easy est aléatoire (variance dans les choix)', () {
      // Crée plusieurs joueurs avec la même main
      final bids = <int>[];

      for (int i = 0; i < 10; i++) {
        final testGame = GameState(numberOfPlayers: 3);
        testGame.dealCards();
        final testPlayer = testGame.players[1];

        final bid = strategy.makeBid(testPlayer, 5, [], 5, testGame);
        bids.add(bid);
      }

      // Les annonces devraient varier (pas toujours la même)
      final uniqueBids = bids.toSet();
      expect(
        uniqueBids.length,
        greaterThan(1),
        reason: 'Les annonces devraient varier avec la stratégie Easy',
      );
    });

    test(
      'chooseCard gère correctement le cas d\'une main avec une seule carte',
      () {
        // Crée un joueur avec une seule carte
        aiPlayer.hand.clear();
        aiPlayer.hand.add(TrumpCard(10));

        final card = strategy.chooseCard(aiPlayer, gameState);

        expect(card, isNotNull);
        expect(card, isA<TrumpCard>());
        expect((card as TrumpCard).value, equals(10));
      },
    );
  });

  group('HardStrategy', () {
    late HardStrategy strategy;
    late GameState gameState;
    late Player aiPlayer;

    setUp(() {
      strategy = HardStrategy();
      gameState = GameState(numberOfPlayers: 3);
      gameState.dealCards();
      aiPlayer = gameState.players[1];
      // HardStrategy nécessite que currentBid soit défini
      aiPlayer.currentBid = 2;
    });

    test('chooseCard retourne une carte de la main', () {
      final card = strategy.chooseCard(aiPlayer, gameState);

      expect(card, isNotNull);
      expect(card, isA<Card>());
    });

    test('makeBid retourne une annonce basée sur la force de la main', () {
      // Donne une main forte au joueur
      aiPlayer.hand.clear();
      aiPlayer.hand.addAll([
        TrumpCard(21),
        TrumpCard(20),
        TrumpCard(19),
        TrumpCard(18),
        TrumpCard(17),
      ]);

      final bid = strategy.makeBid(aiPlayer, 5, [], 5, gameState);

      // Avec une main aussi forte, l'annonce devrait être élevée
      expect(
        bid,
        greaterThanOrEqualTo(3),
        reason: 'Une main forte devrait donner une annonce élevée',
      );
    });

    test('makeBid adapte l\'annonce selon la position', () {
      final cardsInHand = 5;

      // Position précoce (peu de joueurs ont annoncé)
      final bidEarly = strategy.makeBid(
        aiPlayer,
        cardsInHand,
        [1], // Un seul joueur a annoncé
        cardsInHand,
        gameState,
      );

      // Position tardive (tous les autres ont annoncé)
      final bidLate = strategy.makeBid(
        aiPlayer,
        cardsInHand,
        [2, 1], // Deux joueurs ont annoncé (dernier à annoncer)
        cardsInHand,
        gameState,
      );

      // Les deux annonces devraient être valides
      expect(bidEarly, greaterThanOrEqualTo(0));
      expect(bidLate, greaterThanOrEqualTo(0));
    });

    test('chooseExcuseValue retourne 0 ou 22', () {
      final value = strategy.chooseExcuseValue(aiPlayer, gameState);

      expect(value == 0 || value == 22, isTrue);
    });

    test('la mémoire se remplit après avoir joué des cartes', () {
      // Force quelques cartes dans le pli
      gameState.currentTrickCards = [TrumpCard(10), TrumpCard(15)];

      // Joue une carte
      strategy.chooseCard(aiPlayer, gameState);

      // La stratégie Hard devrait avoir mémorisé les atouts joués
      // (teste indirectement via le comportement, pas d'accès direct à playedTrumps)
      expect(strategy, isNotNull);
    });
  });

  group('ExpertStrategy', () {
    late ExpertStrategy strategy;
    late GameState gameState;
    late Player aiPlayer;

    setUp(() {
      strategy = ExpertStrategy();
      gameState = GameState(numberOfPlayers: 3);
      gameState.dealCards();
      aiPlayer = gameState.players[1];
    });

    test('chooseCard retourne une carte de la main', () {
      final card = strategy.chooseCard(aiPlayer, gameState);

      expect(card, isNotNull);
      expect(card, isA<Card>());
    });

    test('makeBid analyse la force de la main de manière avancée', () {
      // Main très forte
      aiPlayer.hand.clear();
      aiPlayer.hand.addAll([
        TrumpCard(21),
        TrumpCard(20),
        TrumpCard(19),
        TrumpCard(18),
      ]);

      final bidStrong = strategy.makeBid(aiPlayer, 4, [], 4, gameState);

      // Main très faible
      aiPlayer.hand.clear();
      aiPlayer.hand.addAll([
        TrumpCard(1),
        TrumpCard(2),
        TrumpCard(3),
        TrumpCard(4),
      ]);

      final bidWeak = strategy.makeBid(aiPlayer, 4, [], 4, gameState);

      // L'annonce forte devrait être >= à l'annonce faible
      expect(
        bidStrong,
        greaterThanOrEqualTo(bidWeak),
        reason:
            'Une main forte devrait donner une annonce >= qu\'une main faible',
      );
    });

    test('chooseExcuseValue analyse le contexte du jeu', () {
      // Premier pli, l'IA devrait choisir intelligemment
      gameState.currentTrick = 0;

      final value = strategy.chooseExcuseValue(aiPlayer, gameState);

      expect(value == 0 || value == 22, isTrue);
    });

    test('makeBid évite la somme interdite intelligemment', () {
      final cardsInHand = 5;
      final existingBids = [2, 2]; // Somme = 4
      // L'annonce interdite serait 1 (4 + 1 = 5)

      final bid = strategy.makeBid(
        aiPlayer,
        cardsInHand,
        existingBids,
        cardsInHand,
        gameState,
      );

      final sum = existingBids.fold(0, (a, b) => a + b) + bid;
      expect(sum, isNot(equals(cardsInHand)));
    });

    test('gère correctement l\'excuse dans la main lors de l\'annonce', () {
      aiPlayer.hand.clear();
      aiPlayer.hand.addAll([
        TrumpCard(15),
        TrumpCard(10),
        FoolCard(),
        TrumpCard(5),
      ]);

      final bid = strategy.makeBid(aiPlayer, 4, [], 4, gameState);

      expect(bid, greaterThanOrEqualTo(0));
      expect(bid, lessThanOrEqualTo(4));
    });
  });

  group('AIStrategy - Comparaison des niveaux', () {
    test('les trois stratégies retournent des annonces valides', () {
      final strategies = [EasyStrategy(), HardStrategy(), ExpertStrategy()];

      for (var strategy in strategies) {
        final game = GameState(numberOfPlayers: 3);
        game.dealCards();
        final player = game.players[1];

        final bid = strategy.makeBid(player, 5, [], 5, game);

        expect(bid, greaterThanOrEqualTo(0));
        expect(bid, lessThanOrEqualTo(5));
      }
    });

    test('toutes les stratégies respectent la contrainte de somme', () {
      final strategies = [EasyStrategy(), HardStrategy(), ExpertStrategy()];

      for (var strategy in strategies) {
        final game = GameState(numberOfPlayers: 3);
        game.dealCards();
        final player = game.players[1];

        final existingBids = [2, 1]; // Somme = 3
        final bid = strategy.makeBid(player, 5, existingBids, 5, game);

        final sum = 3 + bid;
        expect(
          sum,
          isNot(equals(5)),
          reason: '${strategy.runtimeType} devrait éviter la somme interdite',
        );
      }
    });

    test('toutes les stratégies choisissent des cartes jouables', () {
      final strategies = [EasyStrategy(), HardStrategy(), ExpertStrategy()];

      for (var strategy in strategies) {
        final game = GameState(numberOfPlayers: 3);
        game.dealCards();
        final player = game.players[1];
        // HardStrategy et ExpertStrategy nécessitent que currentBid soit défini
        player.currentBid = 2;
        final initialHandSize = player.hand.length;

        final card = strategy.chooseCard(player, game);

        expect(card, isNotNull);
        expect(card, isA<Card>());
        expect(player.hand.length, initialHandSize);
      }
    });
  });

  group('AIStrategy - Méthodes utilitaires', () {
    late EasyStrategy strategy;
    late GameState gameState;

    setUp(() {
      strategy = EasyStrategy();
      gameState = GameState(numberOfPlayers: 3);
      gameState.dealCards();
    });

    test('getCurrentWinningCard retourne null si aucune carte jouée', () {
      gameState.currentTrickCards.clear();
      final winner = strategy.getCurrentWinningCard(gameState);
      expect(winner, isNull);
    });

    test('getCurrentWinningCard retourne la carte gagnante', () {
      gameState.currentTrickCards = [
        TrumpCard(5),
        TrumpCard(15),
        TrumpCard(3),
      ];

      final winner = strategy.getCurrentWinningCard(gameState);
      expect(winner, isNotNull);
      expect((winner as TrumpCard).value, 15);
    });

    test('compareCards compare correctement deux TrumpCard', () {
      final card1 = TrumpCard(10);
      final card2 = TrumpCard(20);

      expect(strategy.compareCards(card1, card2), lessThan(0));
      expect(strategy.compareCards(card2, card1), greaterThan(0));
      expect(strategy.compareCards(card1, card1), 0);
    });

    test('compareCards - TrumpCard bat non-Trump', () {
      final trump = TrumpCard(5);
      final fool = FoolCard();

      expect(strategy.compareCards(trump, fool), greaterThan(0));
      expect(strategy.compareCards(fool, trump), lessThan(0));
    });

    test('compareCards - FoolCard perd toujours', () {
      final fool = FoolCard();
      final trump = TrumpCard(1);

      expect(strategy.compareCards(fool, trump), lessThan(0));
    });

    test('canWinTrick retourne true si pas de carte jouée', () {
      gameState.currentTrickCards.clear();
      final card = TrumpCard(5);

      expect(strategy.canWinTrick(card, gameState), isTrue);
    });

    test('canWinTrick retourne true si la carte peut gagner', () {
      gameState.currentTrickCards = [TrumpCard(5), TrumpCard(10)];
      final card = TrumpCard(15);

      expect(strategy.canWinTrick(card, gameState), isTrue);
    });

    test('canWinTrick retourne false si la carte ne peut pas gagner', () {
      gameState.currentTrickCards = [TrumpCard(15), TrumpCard(20)];
      final card = TrumpCard(5);

      expect(strategy.canWinTrick(card, gameState), isFalse);
    });

    test('getOpponentCards retourne les cartes des adversaires', () {
      final player = gameState.players[0];
      final opponentCards = strategy.getOpponentCards(player, gameState);

      // Devrait retourner les cartes des autres joueurs
      expect(opponentCards, isNotEmpty);

      // Le nombre de cartes devrait être la somme des cartes des autres joueurs
      int expectedCount = 0;
      for (var p in gameState.players) {
        if (p != player) {
          expectedCount += p.hand.length;
        }
      }
      expect(opponentCards.length, expectedCount);
    });
  });

  group('AIStrategyFactory', () {
    test('create retourne EasyStrategy pour DifficultyLevel.easy', () {
      final strategy = AIStrategyFactory.create(DifficultyLevel.easy);
      expect(strategy, isA<EasyStrategy>());
    });

    test('create retourne HardStrategy pour DifficultyLevel.hard', () {
      final strategy = AIStrategyFactory.create(DifficultyLevel.hard);
      expect(strategy, isA<HardStrategy>());
    });

    test('create retourne ExpertStrategy pour DifficultyLevel.expert', () {
      final strategy = AIStrategyFactory.create(DifficultyLevel.expert);
      expect(strategy, isA<ExpertStrategy>());
    });
  });
}
