# Tarot Africain

![Flutter CI](https://github.com/R-Gld/projet_UE_dev_mobile_tarot_africain/workflows/Flutter%20CI/badge.svg)
[![Flutter](https://img.shields.io/badge/Flutter-3.24.0-blue.svg)](https://flutter.dev/)
[![Tests](https://img.shields.io/badge/tests-78%20passing-success.svg)](https://github.com/VOTRE_USERNAME/projet_dev_mobile/actions)
[![codecov](https://codecov.io/gh/R-Gld/projet_UE_dev_mobile_tarot_africain/graph/badge.svg?token=8ePSPrgHDg)](https://codecov.io/gh/R-Gld/projet_UE_dev_mobile_tarot_africain)

Jeu de Tarot Africain développé en Flutter avec IA multi-niveaux.

## Fonctionnalités

- 🎮 **Jeu complet de Tarot Africain** : 5 tours de jeu avec cartes décroissantes (5→1)
- 🤖 **3 niveaux d'IA** : Easy, Hard, Expert avec stratégies distinctes
- 👥 **3-4 joueurs** : 1 humain + 2-3 IA
- 🎯 **Système d'annonces** : Avec contrainte de somme interdite
- 🏆 **Système de vies** : Configurable de 1 à 13 vies (Roi)
- 🌓 **Thème clair/sombre** : Basculement avec persistance
- 🔊 **Effets sonores** : Sons de cartes et feedback audio
- 📊 **Tableau des scores** : Suivi en temps réel

## Technologies

- **Flutter** : Framework UI cross-platform
- **Provider** : Gestion d'état
- **SharedPreferences** : Persistance locale
- **AudioPlayers** : Gestion audio

## Installation

### Prérequis

- Flutter SDK
- Dart

### Installation

```bash
# Cloner le repository
git clone https://github.com/VOTRE_USERNAME/projet_dev_mobile.git
cd projet_dev_mobile

# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run
```

## Tests

```bash
# Lancer tous les tests
flutter test

# Tests avec couverture
flutter test --coverage

# Générer le rapport HTML
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## Architecture

```
lib/
├── constants/           # Constantes du jeu
├── models/             # Modèles de données
│   ├── card.dart
│   ├── player.dart
│   ├── game_state.dart
│   └── strategy/       # Stratégies IA
├── screens/            # Écrans principaux
├── widgets/            # Widgets réutilisables
├── services/           # Services (son, thème)
└── themes/             # Thèmes de l'app
```

## Contribution

Projet dans le cadre de l'UE Développement Mobile du Master 1 - Ingenierie Système et Logiciel de Besançon.

## Licence

MIT License
