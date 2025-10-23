import 'package:flutter/material.dart' show Image;


enum CardType {
  ordinary, // Ordinaire
  trump,    // Atout
  fool,     // Excuse
}

enum CardColor {
  hearts("coeur", '\u2665'),    // Coeurs
  diamonds("carreau", '\u2666'),  // Carreaux
  clubs("trèfle", '\u2663'),     // Trèfles
  spades("pique", '\u2660'),    // Piques
  none("", '\u0000');      // Aucun (pour l'Excuse & les Atouts)

  final String name;
  final String subName;

  const CardColor(this.name, this.subName);

}

enum CardValue {
  one("as"),    // 1
  two("2"),    // 2
  three("3"),  // 3
  four("4"),   // 4
  five("5"),   // 5
  six("6"),    // 6
  seven("7"),  // 7
  eight("8"),  // 8
  nine("9"),   // 9
  ten("10"),    // 10
  jack("valet"),   // Valet
  knight("cavalier"), // Cavalier
  queen("dame"),  // Dame
  king("roi"),   // Roi
  trump1("1"), // Atout 1
  trump2("2"), // Atout 2
  trump3("3"), // Atout 3
  trump4("4"), // Atout 4
  trump5("5"), // Atout 5
  trump6("6"), // Atout 6
  trump7("7"), // Atout 7
  trump8("8"), // Atout 8
  trump9("9"), // Atout 9
  trump10("10"),// Atout 10
  trump11("11"),// Atout 11
  trump12("12"),// Atout 12
  trump13("13"),// Atout 13
  trump14("14"),// Atout 14
  trump15("15"),// Atout 15
  fool("excuse");   // Excuse

  const CardValue(String name);

  String get subNameForOrdinary {
    if (index > CardValue.king.index) {
      throw UnimplementedError("subNameForOrdinary is only for ordinary cards");
    }
    return switch (this) {
      CardValue.one => "A",
      CardValue.jack => "V",
      CardValue.knight => "C",
      CardValue.queen => "D",
      CardValue.king => "R",
      _ => name,
    };
  }

}

abstract class Card {
  
  final CardType type;
  final CardColor color;
  final CardValue value;

  const Card({required this.type, required this.color, required this.value});

  final String _assetPathPrefix = 'assets/images/cards/CaJ-TaroTv1-';
  final String _assetExtension = '.png';
  String get assetSuffix;
  Image get frontImageAsset => Image.asset('$_assetPathPrefix$assetSuffix$_assetExtension');
  Image get backImageAsset => Image.asset('${_assetPathPrefix}Dos$_assetExtension');

  @override
  String toString();
  String toSubName();
}