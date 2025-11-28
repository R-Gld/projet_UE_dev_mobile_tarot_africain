/// Centralisation des chaînes de caractères de l'application
/// Similaire au fichier strings.xml d'Android
class AppStrings {
  // Constructeur privé pour empêcher l'instanciation
  AppStrings._();

  // === HOME SCREEN ===
  static const appTitle = 'Tarot Africain';
  static const appSubtitle = 'Projet Développement Mobile - Master 1 ISL';
  static const themeTooltip = 'Changer le thème';
  static const numberOfPlayers = 'Nombre de joueurs';
  static const numberOfLives = 'Nombre de vies';
  static const playButton = 'Jouer';
  static const playersLabel = 'joueurs';

  // Lives descriptions
  static const livesLong = 'Partie longue - Plus de stratégie';
  static const livesBalanced = 'Partie équilibrée';
  static const livesFast = 'Partie rapide - Plus intense';
  static const livesVeryFast = 'Partie très rapide - Risque maximal';

  // Card ranks
  static const rankKing = 'K';
  static const rankKnight = 'C';
  static const rankJack = 'V';
  static const rankAce = 'A';

  // === GAME SCREEN ===
  static const quitDialogTitle = 'Quitter la partie ?';
  static const quitDialogMessage =
      'Êtes-vous sûr de vouloir quitter la partie en cours ?';
  static const cancelButton = 'Annuler';
  static const quitButton = 'Quitter';

  // Difficulty levels
  static const difficultyEasy = 'Facile';
  static const difficultyHard = 'Difficile';
  static const difficultyExpert = 'Expert';

  // === BIDDING PHASE ===
  static const biddingPhaseTitle = 'Phase d\'annonces';
  static const makeYourBid = 'Faites votre annonce';
  static const noBids = 'Aucune';

  // === DIALOGS ===
  static const gameOverTitle = 'Partie terminée !';
  static const backToMenuButton = 'Retour au menu';
  static const newGameButton = 'Nouvelle partie';

  static const excuseValueTitle = 'Choisissez la valeur de l\'Excuse';
  static const excuseValueInstruction = 'L\'Excuse peut valoir :';
  static const excuseLoseTrick = 'Perdre le pli';
  static const excuseWinTrick = 'Gagner le pli';

  static const bidDialogTitle = 'Faites votre annonce';
  static const bidDialogInstruction = 'Combien de plis pensez-vous remporter ?';
  static const bidErrorInvalidSum =
      'État invalide : la somme des annonces existantes ne peut pas égaler le total des cartes.';

  // === DIFFICULTY SELECTOR ===
  static const difficultyTitle = 'Niveau de difficulté';
  static const difficultyEasyDesc = 'Joue aléatoirement';
  static const difficultyHardDesc = 'Compte les cartes';
  static const difficultyExpertDesc = 'Stratégie avancée';

  // === THEME SELECTOR ===
  static const themeTitle = 'Thème de l\'application';
  static const themeSystem = 'Système';
  static const themeSystemDesc = 'Suit les paramètres du système';
  static const themeLight = 'Clair';
  static const themeLightDesc = 'Thème lumineux';
  static const themeDark = 'Sombre';
  static const themeDarkDesc = 'Thème sombre';
  static const closeButton = 'Fermer';

  // === GAME WIDGETS ===
  static const yourHiddenCard = 'Votre carte (cachée)';
  static const playCardButton = 'Jouer la carte';
  static const blindRoundTitle = 'Dernier tour - Cartes des adversaires';
  static const noCards = 'Aucune carte';

  // === DYNAMIC STRINGS (fonctions avec paramètres) ===

  /// Retourne "Tour X/Y" pour l'AppBar
  static String roundCounter(int current, int total) => 'Tour $current/$total';

  /// Retourne "Nom: Annonce" pour l'affichage des paris
  static String playerBid(String name, int? bid) => '$name: ${bid ?? "..."}';

  /// Retourne "Nom gagne avec X points !"
  static String winnerMessage(String name, int score) =>
      '$name gagne avec $score points !';

  /// Retourne "Votre annonce: X - Plis: Y"
  static String yourBidAndTricks(int? bid, int tricks) =>
      'Votre annonce: ${bid ?? "?"} - Plis: $tricks';

  /// Retourne "Pli X/Y"
  static String trickCounter(int current, int total) => 'Pli $current/$total';

  /// Retourne "Annonces actuelles: X, Y, Z" ou "Aucune"
  static String currentBids(List<int> bids) =>
      'Annonces actuelles: ${bids.isEmpty ? noBids : bids.join(", ")}';
}
