import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_dev_mobile/widgets/dialogs/game_over_dialog.dart';
import 'package:projet_dev_mobile/models/player.dart';

void main() {
  group('GameOverDialog', () {
    late Player winner;
    late bool backToMenuCalled;
    late bool newGameCalled;

    setUp(() {
      winner = Player(name: 'Alice', isHuman: true, score: 15);
      backToMenuCalled = false;
      newGameCalled = false;
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: Scaffold(
          body: GameOverDialog(
            winner: winner,
            onBackToMenu: () {
              backToMenuCalled = true;
            },
            onNewGame: () {
              newGameCalled = true;
            },
          ),
        ),
      );
    }

    testWidgets('affiche le titre "Partie terminée !"', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Partie terminée !'), findsOneWidget);
    });

    testWidgets('affiche le nom et le score du gagnant', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.textContaining('Alice'), findsOneWidget);
      expect(find.textContaining('15 points'), findsOneWidget);
    });

    testWidgets('affiche le bouton "Retour au menu"', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Retour au menu'), findsOneWidget);
    });

    testWidgets('affiche le bouton "Nouvelle partie"', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Nouvelle partie'), findsOneWidget);
    });

    testWidgets('appelle onBackToMenu quand le bouton est cliqué', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text('Retour au menu'));
      await tester.pumpAndSettle();

      expect(backToMenuCalled, isTrue);
    });

    testWidgets('appelle onNewGame quand le bouton est cliqué', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text('Nouvelle partie'));
      await tester.pumpAndSettle();

      expect(newGameCalled, isTrue);
    });

    testWidgets('affiche correctement pour un joueur IA gagnant', (
      tester,
    ) async {
      final aiWinner = Player(name: 'Bob', isHuman: false, score: 20);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GameOverDialog(
              winner: aiWinner,
              onBackToMenu: () {},
              onNewGame: () {},
            ),
          ),
        ),
      );

      expect(find.textContaining('Bob'), findsOneWidget);
      expect(find.textContaining('20 points'), findsOneWidget);
    });
  });
}
