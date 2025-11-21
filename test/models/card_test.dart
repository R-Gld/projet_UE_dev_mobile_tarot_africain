import 'package:flutter_test/flutter_test.dart';
import 'package:projet_dev_mobile/models/card.dart';

void main() {
  group('TrumpCard', () {

    test('atout de valeur plus élevée gagne', () {
      final t1 = TrumpCard(3);
      final t2 = TrumpCard(17);

      expect(t2.compareTo(t1) > 0, isTrue);
      expect(t1.compareTo(t2) < 0, isTrue);
    });

    test('contre Excuse sans valeur, atout gagne', () {
      final trump = TrumpCard(10);
      final fool = FoolCard(); // chosenValue = null

      expect(trump.compareTo(fool) > 0, isTrue);
      expect(fool.compareTo(trump) < 0, isTrue);
    });

    test('contre Excuse avec valeur choisie (0/22)', () {
      final trump10 = TrumpCard(10);
      final trump20 = TrumpCard(20);
      final foolWeak = FoolCard(chosenValue: 0);
      final foolStrong = FoolCard(chosenValue: 22);

      expect(foolWeak.compareTo(trump10) < 0, isTrue);
      expect(trump10.compareTo(foolWeak) > 0, isTrue);

      expect(foolStrong.compareTo(trump20) > 0, isTrue);
      expect(trump20.compareTo(foolStrong) < 0, isTrue);
    });
  });

  group('FoolCard (Excuse)', () {
    test('sans valeur choisie, perd toujours', () {
      final fool = FoolCard();
      final trump = TrumpCard(1);

      expect(fool.chosenValue, isNull);
      expect(fool.compareTo(trump) < 0, isTrue);
    });

    test('resetValue remet chosenValue a null', () {
      final fool = FoolCard(chosenValue: 22);
      fool.resetValue();
      expect(fool.chosenValue, isNull);
    });

    test('setValue accepte que 0 ou 22', () {
      final fool = FoolCard();
      fool.setValue(0);
      expect(fool.chosenValue, 0);

      fool.setValue(22);
      expect(fool.chosenValue, 22);

      for(int i = -5; i <= 25; i++) {
        if (i != 0 && i != 22) {
          expect(() => fool.setValue(i),
              throwsA(isA<ArgumentError>()));
        }
      }
    });
  });
}
