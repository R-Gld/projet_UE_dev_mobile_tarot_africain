import 'card.dart';

class FoolCard extends Card {

  static final List<FoolCard> allCards = [FoolCard()];

  FoolCard(): super(type: CardType.fool, color: CardColor.none, value: CardValue.fool);
  @override
  String get assetSuffix => "Exc";

  @override
  String toString() => "Excuse";

  @override
  String toSubName() => "EX";
}