import 'dart:math';
import 'card.dart';
import 'player.dart';

// État du jeu complet
class GameState {
  final int numberOfPlayers;
  late List<Player> players;
  List<Card> deck = [];
  int currentRound = 1; // 1 à 5
  int currentTrick = 0; // Pli actuel dans le tour
  int currentPlayerIndex = 0;
  int dealerIndex = 0;
  List<Card> currentTrickCards = [];
  List<int> currentTrickPlayerIndices = [];
  bool gameOver = false;
  Player? winner;

  // État spécial pour le dernier tour
  bool isLastRound = false;
  bool showingCardsBeforeBid = false;

  GameState({required this.numberOfPlayers}) {
    _initializePlayers();
    _initializeDeck();
    shuffleDeck();
  }

  void _initializePlayers() {
    players = [
      Player(name: 'Vous', isHuman: true),
    ];

    List<String> botNames = ['Bot Alice', 'Bot Bob', 'Bot Charlie'];
    for (int i = 1; i < numberOfPlayers; i++) {
      players.add(Player(name: botNames[i - 1], isHuman: false));
    }
  }

  void _initializeDeck() {
    deck.clear();

    // Cartes ordinaires (2 à As dans chaque couleur)
    for (var suit in CardSuit.values) {
      for (int rank = 2; rank <= 14; rank++) {
        deck.add(OrdinaryCard(suit, rank));
      }
    }

    // Atouts (1 à 21)
    for (int value = 1; value <= 21; value++) {
      deck.add(TrumpCard(value));
    }

    // L'Excuse
    deck.add(FoolCard());
  }

  void shuffleDeck() {
    deck.shuffle(Random());
  }

  int getCardsPerRound() {
    return 6 - currentRound; // 5, 4, 3, 2, 1
  }

  void dealCards() {
    int cardsPerPlayer = getCardsPerRound();
    int cardIndex = 0;

    for (var player in players) {
      player.resetForRound();
      for (int i = 0; i < cardsPerPlayer; i++) {
        player.hand.add(deck[cardIndex++]);
      }
      player.sortHand();
    }
  }

  void nextRound() {
    currentRound++;
    currentTrick = 0;
    currentPlayerIndex = (dealerIndex + 1) % numberOfPlayers;
    currentTrickCards.clear();
    currentTrickPlayerIndices.clear();

    if (currentRound > 5) {
      checkGameOver();
    } else {
      isLastRound = currentRound == 5;
      shuffleDeck();
      dealCards();
    }
  }

  void checkGameOver() {
    // Vérifier si quelqu'un a atteint 0 ou moins
    Player? loser;
    for (var player in players) {
      if (player.score <= 0) {
        loser = player;
        break;
      }
    }

    if (loser != null) {
      gameOver = true;
      // Le gagnant est celui avec le plus de points
      winner = players.reduce((a, b) => a.score > b.score ? a : b);
    }
  }

  void updateScores() {
    for (var player in players) {
      if (player.currentBid != null) {
        int diff = (player.tricksWon - player.currentBid!).abs();
        if (player.tricksWon != player.currentBid) {
          player.score -= diff;
        }
      }
    }
  }

  bool canPlayCard(Player player, Card card) {
    if (currentTrickCards.isEmpty) {
      return true; // Premier à jouer, peut jouer n'importe quoi
    }

    Card leadCard = currentTrickCards[0];

    // L'Excuse peut toujours être jouée
    if (card.isFool) return true;

    // Si atout demandé
    if (leadCard.isTrump && !leadCard.isFool) {
      // Doit jouer un atout si possible
      bool hasTrump = player.hand.any((c) => c.isTrump);
      if (hasTrump) {
        return card.isTrump;
      }
      return true; // Pas d'atout, peut jouer ce qu'on veut
    }

    // Si carte ordinaire demandée
    if (leadCard is OrdinaryCard) {
      CardSuit leadSuit = leadCard.suit;
      bool hasSuit = player.hand.any((c) => c is OrdinaryCard && c.suit == leadSuit);

      if (hasSuit) {
        // Doit suivre la couleur
        if (card is OrdinaryCard) {
          return card.suit == leadSuit;
        }
        return false; // Ne peut pas jouer un atout si on a la couleur
      }

      // Pas la couleur : doit jouer un atout si possible
      bool hasTrump = player.hand.any((c) => c.isTrump);
      if (hasTrump) {
        return card.isTrump;
      }

      return true; // Ni couleur ni atout, peut jouer ce qu'on veut
    }

    return true;
  }

  void playCard(Player player, Card card) {
    currentTrickCards.add(card);
    currentTrickPlayerIndices.add(players.indexOf(player));
    player.hand.remove(card);
  }

  int determineTrickWinner() {
    if (currentTrickCards.isEmpty) return currentPlayerIndex;

    Card leadCard = currentTrickCards[0];
    CardSuit? leadSuit;

    if (leadCard is OrdinaryCard && !leadCard.isFool) {
      leadSuit = leadCard.suit;
    }

    int winnerIndex = 0;
    Card winningCard = currentTrickCards[0];

    for (int i = 1; i < currentTrickCards.length; i++) {
      if (currentTrickCards[i].compareTo(winningCard, leadSuit: leadSuit) > 0) {
        winningCard = currentTrickCards[i];
        winnerIndex = i;
      }
    }

    return currentTrickPlayerIndices[winnerIndex];
  }

  void completeTrick() {
    int winnerIndex = determineTrickWinner();
    players[winnerIndex].tricksWon++;

    currentTrickCards.clear();
    currentTrickPlayerIndices.clear();
    currentPlayerIndex = winnerIndex;
    currentTrick++;
  }
}