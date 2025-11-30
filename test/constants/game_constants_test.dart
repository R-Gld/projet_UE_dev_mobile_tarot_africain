import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_dev_mobile/constants/game_constants.dart';

void main() {
  group('GameConstants', () {
    test('totalRounds est défini correctement', () {
      expect(GameConstants.totalRounds, 5);
    });

    test('defaultLives est défini correctement', () {
      expect(GameConstants.defaultLives, 13);
    });

    test('totalCards est défini correctement', () {
      expect(GameConstants.totalCards, 22);
    });

    test('totalTrumpCards est défini correctement', () {
      expect(GameConstants.totalTrumpCards, 21);
    });

    test('durées d\'animation sont définies', () {
      expect(
        GameConstants.shortAnimationDuration,
        const Duration(milliseconds: 200),
      );
      expect(GameConstants.aiBidDelay, const Duration(milliseconds: 500));
      expect(GameConstants.aiPlayDelay, const Duration(milliseconds: 800));
      expect(GameConstants.trickCompletionDelay, const Duration(seconds: 2));
      expect(
        GameConstants.gameOverDialogDelay,
        const Duration(milliseconds: 500),
      );
    });

    test('dimensions UI sont définies', () {
      expect(GameConstants.cardWidth, 70.0);
      expect(GameConstants.handHeight, 118.0);
      expect(GameConstants.selectedCardBorderWidth, 3.0);
    });

    test('espacements sont définis', () {
      expect(GameConstants.spacingXSmall, 4.0);
      expect(GameConstants.spacingSmall, 8.0);
      expect(GameConstants.spacingMedium, 12.0);
      expect(GameConstants.spacingLarge, 16.0);
      expect(GameConstants.spacingXLarge, 20.0);
      expect(GameConstants.spacingXXLarge, 30.0);
    });

    test('tailles d\'icônes sont définies', () {
      expect(GameConstants.iconSizeSmall, 20.0);
      expect(GameConstants.iconSizeMedium, 28.0);
      expect(GameConstants.iconSizeLarge, 32.0);
      expect(GameConstants.iconSizeXLarge, 50.0);
    });

    test('tailles de police sont définies', () {
      expect(GameConstants.fontSizeSmall, 12.0);
      expect(GameConstants.fontSizeMedium, 14.0);
      expect(GameConstants.fontSizeRegular, 15.0);
      expect(GameConstants.fontSizeLarge, 18.0);
      expect(GameConstants.fontSizeXLarge, 20.0);
      expect(GameConstants.fontSizeTitle, 24.0);
    });

    test('rayons de bordure sont définis', () {
      expect(GameConstants.borderRadiusMedium, 8.0);
      expect(GameConstants.borderRadiusLarge, 15.0);
    });

    test('opacités sont définies', () {
      expect(GameConstants.opacityDisabled, 0.0);
      expect(GameConstants.opacityEnabled, 1.0);
    });

    test('effet excuse (glow) est défini', () {
      expect(GameConstants.excuseGlowBlurRadius, 20.0);
      expect(GameConstants.excuseGlowSpreadRadius, 5.0);
      expect(GameConstants.excuseGlowAlpha, 179);
    });

    test('tailles de boutons sont définies', () {
      expect(GameConstants.bidButtonMinSize, const Size(50, 50));
      expect(GameConstants.playCardButtonMinSize, const Size(0, 40));
    });

    test('noms de joueurs IA ne sont pas vides', () {
      expect(GameConstants.aiPlayerNames, isNotEmpty);
      expect(GameConstants.aiPlayerNames.length, greaterThan(10));
      expect(GameConstants.aiPlayerNames, contains('Alice'));
      expect(GameConstants.aiPlayerNames, contains('Bob'));
    });

    test('nom du joueur humain est défini', () {
      expect(GameConstants.humanPlayerName, 'Vous');
    });
  });
}
