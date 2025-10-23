import 'card.dart';

class OrdinaryCard extends Card {

  static final List<OrdinaryCard> allCards = [
    for (var color in [CardColor.hearts, CardColor.diamonds, CardColor.clubs, CardColor.spades])
      for (var value in [
        CardValue.one,
        CardValue.two,
        CardValue.three,
        CardValue.four,
        CardValue.five,
        CardValue.six,
        CardValue.seven,
        CardValue.eight,
        CardValue.nine,
        CardValue.ten,
        CardValue.jack,
        CardValue.knight,
        CardValue.queen,
        CardValue.king,
      ])
        OrdinaryCard(color: color, value: value),
  ];

  OrdinaryCard({required super.color, required super.value}):
        assert(color != CardColor.none),
        assert(value.index <= CardValue.king.index),
        super(type: CardType.ordinary);

  @override
  String get assetSuffix {
    String colorLetter = switch(color) {
      CardColor.hearts => 'C',
      CardColor.diamonds => 'K',
      CardColor.clubs => 'T',
      CardColor.spades => 'P',
      _ => throw UnimplementedError(),
    };

    return '${value.subNameForOrdinary}$colorLetter';
  }

  @override
  String toString() => "${value.name} de ${color.name}";

  @override
  String toSubName() => "${value.subNameForOrdinary}${color.subName}";
}