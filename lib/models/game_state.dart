import 'dart:math';
import '../services/sound_service.dart';
import 'card.dart';
import 'player.dart';

/// État du jeu complet
class GameState {
  /// Nombre de joueurs (3 ou 4)
  final int numberOfPlayers;
  /// Nombre de vies initial pour chaque joueur
  final int initialLives;
  /// Liste des joueurs
  late List<Player> players;
  List<Card> deck = [];
  int currentRound = 1;
  /// Pli actuel dans le tour
  int currentTrick = 0;
  int currentPlayerIndex = 0;
  int dealerIndex = 0;
  /// Cartes jouées dans le pli courant
  List<Card> currentTrickCards = [];
  /// Index des joueurs ayant joué dans le pli courant
  List<int> currentTrickPlayerIndices = [];
  /// Indique si le jeu est terminé
  bool gameOver = false;
  /// Le gagnant du jeu (null si pas encore terminé)
  Player? winner;

  // État spécial pour le dernier tour
  bool isLastRound = false;
  bool showingCardsBeforeBid = false;

  /// Constructeur
  /// Prends en paramètre:
  /// - [numberOfPlayers] le nombre de joueurs (3 ou 4)
  /// - [initialLives] le nombre de vies initial (par défaut 13 = Roi)
  GameState({
    required this.numberOfPlayers,
    this.initialLives = 13,
  }) {
    _initializePlayers();
    _initializeDeck();
    shuffleDeck();
  }

  /// Initialise les joueurs (1 humain + x robots où x = numberOfPlayers - 1)
  void _initializePlayers() {
    players = [
      Player(name: 'Vous', isHuman: true, score: initialLives),
    ];
    Random rdm = Random();
    List<String> names = ['Alice', 'Bob', 'Charlie', 'Alex', 'Camille', 'Robin', 'Maxime', 'Sasha', 'Jade', 'Léo', 'Noa', 'Émilie', 'Théo', 'Manon', 'Lucas', 'Zoé', 'Eliott', 'Anaïs', 'Maël', 'Chloé', 'Enzo', 'Lyana', 'Timéo', 'Aaron', 'Léna', 'Mila', 'Nolan', 'Sarah', 'Hugo', 'Inès', 'Lou', 'Adrian'];
    for (int i = 1; i < numberOfPlayers; i++) {
      String name = names.removeAt(rdm.nextInt(names.length)); // On prends un nom aléatoire dans [names] et on l'enlève pour éviter les doublons
      players.add(Player(name: name, isHuman: false, score: initialLives));
    }
  }

  /// Initialise le paquet de cartes (uniquement Atouts et Excuse)
  void _initializeDeck() {
    deck.clear();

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

    // Si on a dépassé le tour 5, on recommence au tour 1
    if (currentRound > 5) {
      currentRound = 1;
    }

    isLastRound = currentRound == 5;
    shuffleDeck();
    dealCards();
  }

  /// Vérifie si le jeu est terminé
  void evaluateGameEnd() {
    for (var player in players) {
      if (player.score <= 0) {
        gameOver = true;
        // Le gagnant est celui avec le plus de points
        winner = players.reduce((a, b) => a.score > b.score ? a : b);
        return;
      }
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

  /// Joue une carte pour le joueur courant
  /// Prends en paramètre:
  /// - [player] le joueur qui joue la carte
  /// - [card] la carte jouée
  void playCard(Player player, Card card) {
    if(player.isHuman) {
      SoundService.playCard(); // Joue un son si le joueur est humain
    }

    if (card is FoolCard) {
      if (card.chosenValue == null) {
        throw Exception("La valeur de l'Excuse n'a pas été choisie.");
      }
    }

    currentTrickCards.add(card);
    currentTrickPlayerIndices.add(players.indexOf(player));
    player.hand.remove(card);
  }

  /// Détermine le gagnant du pli courant
  /// Retourne l'index du joueur gagnant
  int determineTrickWinner() {
    if (currentTrickCards.isEmpty) return currentPlayerIndex;

    int winnerIndex = 0;
    Card winningCard = currentTrickCards[0];

    for (int i = 1; i < currentTrickCards.length; i++) {
      if (currentTrickCards[i].compareTo(winningCard) > 0) {
        winningCard = currentTrickCards[i];
        winnerIndex = i;
      }
    }

    return currentTrickPlayerIndices[winnerIndex];
  }

  /// Termine le pli courant et met à jour l'état du jeu
  /// Attribue le pli au gagnant et réinitialise les cartes jouées
  void completeTrick() {
    int winnerIndex = determineTrickWinner();
    players[winnerIndex].tricksWon++;

    // Réinitialiser les valeurs des Excuses jouées
    for (var card in currentTrickCards) {
      if (card is FoolCard) {
        card.resetValue();
      }
    }

    currentTrickCards.clear();
    currentTrickPlayerIndices.clear();
    currentPlayerIndex = winnerIndex;
    currentTrick++;
  }
}