import 'card.dart';

class TrumpCard extends Card {

  static final List<TrumpCard> allCards = [
    for (var i = 1; i <= 15; i++)
      TrumpCard(value: CardValue.values[CardValue.trump1.index + i - 1]),
  ];

  TrumpCard({required super.value}):
        assert(value.index >= CardValue.trump1.index && value.index <= CardValue.trump15.index),
        super(type: CardType.trump, color: CardColor.none);

  @override
  String get assetSuffix => '${value.name}AT';

  @override
  String toString() => "Atout ${value.name}";

  @override
  String toSubName() => "AT${value.name}";
}