# Tarot Africain

![Flutter CI](https://github.com/R-Gld/projet_UE_dev_mobile_tarot_africain/workflows/Flutter%20CI/badge.svg)
[![Flutter](https://img.shields.io/badge/Flutter-3.24.0-blue.svg)](https://flutter.dev/)
[![Tests](https://img.shields.io/badge/tests-78%20passing-success.svg)](https://github.com/R-Gld/projet_UE_dev_mobile_tarot_africain/actions)
[![codecov](https://codecov.io/gh/R-Gld/projet_UE_dev_mobile_tarot_africain/graph/badge.svg?token=8ePSPrgHDg)](https://codecov.io/gh/R-Gld/projet_UE_dev_mobile_tarot_africain)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)

Jeu de Tarot Africain développé en Flutter avec IA multi-niveaux.

**🎮 [Jouer en ligne](https://tarot-africain.rgld.fr)**

## À propos du projet

Ce projet a été réalisé dans le cadre de l'**UE Développement Mobile** du **Master 1 Ingénierie Système et Logiciel (ISL)** de l'Université de Franche-Comté à Besançon (année universitaire 2025-2026, semestre 1).

### Note obtenu

- Note obtenu sur le projet: **19,5/20** (97.5%)

- Moyenne de promotion: **13,28/20** (66,4%)

### Objectifs pédagogiques

- **Développement mobile cross-platform** : Maîtrise de Flutter pour créer une application fonctionnant sur Android, iOS, Web, Windows, Linux et macOS
- **Architecture logicielle** : Utilisation de patterns (Provider pour la gestion d'état, Strategy pattern pour les différents niveaux d'IA)
- **Tests et qualité de code** : Tests unitaires avec couverture de code suivie sur Codecov
- **CI/CD** : Intégration continue avec GitHub Actions (tests automatiques, builds multi-plateformes)
- **Déploiement automatisé** : Pipeline de déploiement vers la production avec webhook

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
git clone https://github.com/R-Gld/projet_UE_dev_mobile_tarot_africain.git
cd projet_UE_dev_mobile_tarot_africain

# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run

# Lancer sur une plateforme spécifique
flutter run -d windows    # Windows
flutter run -d linux      # Linux
flutter run -d macos      # macOS
flutter run -d chrome     # Web
flutter run -d android    # Android
flutter run -d ios        # iOS
```

### Plateformes supportées

- 📱 **Android** : Application mobile native
- 🍎 **iOS** : Application mobile native
- 🖥️ **macOS** : Application desktop native
- 🪟 **Windows** : Application desktop native
- 🐧 **Linux** : Application desktop native
- 🌐 **Web** : Application web accessible via navigateur

```bash
# Compiler pour une plateforme spécifique
flutter build windows
flutter build linux
flutter build macos
flutter build web
flutter build apk      # Android
flutter build ios
```

## Tests

```bash
# Lancer tous les tests
flutter test

# Tests avec couverture
flutter test --coverage
```

Le rapport de couverture de code détaillé est disponible sur **[Codecov](https://codecov.io/gh/R-Gld/projet_UE_dev_mobile_tarot_africain)**.

Pour consulter le rapport localement :
```bash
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

## Auteur

Développé par **[R-Gld](https://github.com/R-Gld)**

## Licence

**GPL-3.0 License**

Ce projet est sous licence GNU General Public License v3.0. Toute modification ou distribution de ce projet doit être partagée sous la même licence.
