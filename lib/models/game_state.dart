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

  /// Initialise les joueurs (1 humain + x robots où x = numberOfPlayers - 1)
  void _initializePlayers() {
    players = [
      Player(name: 'Vous', isHuman: true),
    ];
    Random rdm = Random();
    List<String> names = ['Alice', 'Bob', 'Charlie', 'Alex', 'Charlie', 'Camille', 'Robin', 'Maxime', 'Sasha', 'Jade', 'Léo', 'Noa', 'Émilie', 'Théo', 'Manon', 'Lucas', 'Zoé', 'Eliott', 'Anaïs', 'Maël', 'Chloé', 'Enzo', 'Lyana', 'Timéo', 'Aaron', 'Léna', 'Mila', 'Nolan', 'Sarah', 'Hugo', 'Inès', 'Lou', 'Adrian'];
    for (int i = 1; i < numberOfPlayers; i++) {
      String name = names.removeAt(rdm.nextInt(names.length));
      players.add(Player(name: "Bot $name", isHuman: false));
    }
  }

  /// Initialise le paquet de cartes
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

  /// Mélange le paquet de cartes
  void shuffleDeck() {
    deck.shuffle(Random());
  }

  /// Retourne le nombre de cartes à distribuer par joueur selon le tour actuel
  int getCardsPerRound() {
    return 6 - currentRound; // 5, 4, 3, 2, 1
  }

  /// Distribue les cartes aux joueurs
  /// Chaque joueur reçoit un nombre de cartes selon le tour actuel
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

  /// Passe au tour suivant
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

  /// Vérifie si le jeu est terminé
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

  /// Met à jour les scores des joueurs à la fin du tour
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