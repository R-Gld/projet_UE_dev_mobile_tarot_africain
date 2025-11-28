import 'package:flutter/material.dart';

/// Constantes centralisées
/// Ce fichier regroupe toutes les constantes utilisées dans l'application pour faciliter la maintenance
class GameConstants {
  // ========== RÈGLES DU JEU ========== //

  /// Nombre minimum de joueurs autorisé
  static const int minPlayers = 3;

  /// Nombre maximum de joueurs autorisé
  static const int maxPlayers = 4;

  /// Nombre total de tours dans une partie
  static const int totalRounds = 5;

  /// Nombre minimum de vies par joueur
  static const int minLives = 1;

  /// Nombre maximum de vies par joueur (Roi)
  static const int maxLives = 13;

  /// Nombre de vies par défaut (Roi)
  static const int defaultLives = 13;

  /// Nombre total de cartes dans le deck (21 atouts + 1 excuse)
  static const int totalCards = 22;

  /// Nombre de cartes atout (1 à 21)
  static const int totalTrumpCards = 21;

  // ========== DURÉES ET ANIMATIONS ========== //

  /// Durée d'animation courte (transitions UI)
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);

  /// Durée d'animation moyenne (transitions de page)
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);

  /// Délai avant qu'une IA fasse son annonce
  static const Duration aiBidDelay = Duration(milliseconds: 500);

  /// Délai avant qu'une IA joue une carte
  static const Duration aiPlayDelay = Duration(milliseconds: 800);

  /// Délai avant de passer au plis suivant (pour voir les cartes jouées)
  static const Duration trickCompletionDelay = Duration(seconds: 2);

  /// Durée d'affichage des cartes au dernier tour avant les annonces
  static const Duration lastRoundCardPreviewDuration = Duration(seconds: 3);

  /// Délai avant d'afficher le dialog de fin de partie
  static const Duration gameOverDialogDelay = Duration(milliseconds: 500);

  // ========== DIMENSIONS UI ========== //

  /// Largeur standard d'une carte à jouer
  static const double cardWidth = 70.0;

  /// Hauteur de la zone d'affichage de la main du joueur
  static const double handHeight = 118.0;

  /// Épaisseur de la bordure pour une carte sélectionnée
  static const double selectedCardBorderWidth = 3.0;

  // ========== ESPACEMENTS ========== //

  /// Espacement extra petit (4px)
  static const double spacingXSmall = 4.0;

  /// Espacement petit (8px)
  static const double spacingSmall = 8.0;

  /// Espacement moyen (12px)
  static const double spacingMedium = 12.0;

  /// Espacement large (16px)
  static const double spacingLarge = 16.0;

  /// Espacement extra large (20px)
  static const double spacingXLarge = 20.0;

  /// Espacement double extra large (30px)
  static const double spacingXXLarge = 30.0;

  /// Espacement triple extra large (40px)
  static const double spacingXXXLarge = 40.0;

  // ========== TAILLES D'ICÔNES ========== //

  /// Taille d'icône petite
  static const double iconSizeSmall = 20.0;
 
  /// Taille d'icône moyenne
  static const double iconSizeMedium = 28.0;

  /// Taille d'icône large
  static const double iconSizeLarge = 32.0;

  /// Taille d'icône extra large
  static const double iconSizeXLarge = 50.0;

  // ========== TAILLES DE POLICE ========== //

  /// Taille de police petite
  static const double fontSizeSmall = 12.0;

  /// Taille de police moyenne
  static const double fontSizeMedium = 14.0;

  /// Taille de police standard
  static const double fontSizeRegular = 15.0;

  /// Taille de police grande
  static const double fontSizeLarge = 18.0;

  /// Taille de police extra grande
  static const double fontSizeXLarge = 20.0;

  /// Taille de police titre
  static const double fontSizeTitle = 24.0;

  /// Taille de police display
  static const double fontSizeDisplay = 32.0;

  // ========== RAYONS DE BORDURE ========== //

  /// Rayon de bordure moyen
  static const double borderRadiusMedium = 8.0;

  /// Rayon de bordure large
  static const double borderRadiusLarge = 15.0;

  /// Rayon de bordure extra large
  static const double borderRadiusXLarge = 20.0;

  // ========== OPACITÉ ========== //

  /// Opacité pour effet désactivé
  static const double opacityDisabled = 0.0;

  /// Opacité pour effet activé
  static const double opacityEnabled = 1.0;

  // ========== EFFET EXCUSE (GLOW) ========== //

  /// Rayon de flou pour l'effet glow de l'Excuse
  static const double excuseGlowBlurRadius = 20.0;

  /// Spread radius pour l'effet glow de l'Excuse
  static const double excuseGlowSpreadRadius = 5.0;

  /// Transparence de l'effet glow (0-255)
  static const int excuseGlowAlpha = 179;

  // ========== TAILLES DE BOUTONS ========== //

  /// Taille minimum des boutons d'annonce
  static const Size bidButtonMinSize = Size(50, 50);

  /// Taille minimum du bouton "Jouer la carte"
  static const Size playCardButtonMinSize = Size(0, 40);

  // ========== NOMS DE JOUEURS IA ========== //

  /// Liste de noms aléatoires pour les joueurs IA
  static const List<String> aiPlayerNames = [
    'Alice',
    'Bob',
    'Charlie',
    'Alex',
    'Camille',
    'Robin',
    'Maxime',
    'Sasha',
    'Jade',
    'Léo',
    'Noa',
    'Émilie',
    'Théo',
    'Manon',
    'Lucas',
    'Zoé',
    'Eliott',
    'Anaïs',
    'Maël',
    'Chloé',
    'Enzo',
    'Lyana',
    'Timéo',
    'Aaron',
    'Léna',
    'Mila',
    'Nolan',
    'Sarah',
    'Hugo',
    'Inès',
    'Lou',
    'Adrian',
  ];

  /// Nom du joueur humain
  static const String humanPlayerName = 'Vous';

  // ça évite que la classe elle soit instancée
  GameConstants._();
}
