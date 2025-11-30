import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'game_screen.dart';
import '../models/strategy/ai_strategy.dart';
import '../widgets/settings/difficulty_selector.dart';
import '../widgets/settings/theme_selector.dart';
import '../widgets/dialogs/pdf_viewer_dialog.dart';
import '../services/theme_service.dart';
import '../themes/app_themes.dart';
import '../constants/app_strings.dart';

/// Écran d'accueil pour choisir le nombre de joueurs et la difficulté
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? selectedPlayers;
  DifficultyLevel selectedDifficulty = DifficultyLevel.expert;
  int selectedLives = 13; // Valeur par défaut : Roi (13)

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final isDark = themeService.isDarkMode(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppThemes.getHomeGradient(context, isDark),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Boutons en haut (PDF à gauche, thème à droite)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Bouton PDF des consignes en haut à gauche
                      // Uniquement disponible pour mobile pour une raison qui m'échappe (le pdf s'affiche pas sur web browser)
                      // pas tester sur IOS
                      // TODO fix ça
                      if (!kIsWeb)
                        IconButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => const PdfViewerDialog(
                                assetPath: 'assets/pdf/consignes.pdf',
                                title: 'Consignes du projet',
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.description,
                            color: Colors.white,
                            size: 28,
                          ),
                          tooltip: 'Consignes du projet',
                        ),
                      // Bouton de thème en haut à droite
                      IconButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => const ThemeSelector(),
                          );
                        },
                        icon: Icon(
                          isDark ? Icons.dark_mode : Icons.light_mode,
                          color: Colors.white,
                          size: 28,
                        ),
                        tooltip: AppStrings.themeTooltip,
                      ),
                    ],
                  ),

                  const Text(
                    AppStrings.appTitle,
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 10,
                          color: Colors.black26,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    AppStrings.appSubtitle,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // Sélection du nombre de joueurs
                  const Text(
                    AppStrings.numberOfPlayers,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildPlayerButton(3, isDark),
                      const SizedBox(width: 20),
                      _buildPlayerButton(4, isDark),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Sélection du nombre de vies
                  const Text(
                    AppStrings.numberOfLives,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildLivesSelector(isDark),

                  const SizedBox(height: 30),

                  // Sélection de la difficulté
                  DifficultySelector(
                    selectedLevel: selectedDifficulty,
                    onLevelSelected: (level) {
                      setState(() {
                        selectedDifficulty = level;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  // Bouton Jouer
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: selectedPlayers != null ? 1.0 : 0.5,
                    child: ElevatedButton.icon(
                      onPressed: selectedPlayers != null
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GameScreen(
                                    numberOfPlayers: selectedPlayers!,
                                    difficulty: selectedDifficulty,
                                    initialLives: selectedLives,
                                  ),
                                ),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.play_arrow, size: 28),
                      label: const Text(
                        AppStrings.playButton,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 60,
                          vertical: 20,
                        ),
                        backgroundColor: Colors.white,
                        foregroundColor: AppThemes.primaryAccentColor.shade700,
                        disabledBackgroundColor: Colors.grey.shade400,
                        disabledForegroundColor: Colors.grey.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Bouton pour sélectionner le nombre de joueurs
  Widget _buildPlayerButton(int players, bool isDark) {
    bool isSelected = selectedPlayers == players;

    return InkWell(
      onTap: () {
        setState(() {
          selectedPlayers = players;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white
              : (isDark ? AppThemes.overlayDark : AppThemes.overlayLight),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.amber : Colors.transparent,
            width: 4,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(51),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people,
              size: 50,
              color: AppThemes.primaryColor.shade700,
            ),
            const SizedBox(height: 3),
            Text(
              '$players',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppThemes.primaryColor.shade700,
              ),
            ),
            Text(
              AppStrings.playersLabel,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }

  /// Sélecteur du nombre de vies initial
  Widget _buildLivesSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemes.overlayDark : AppThemes.overlayLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(51),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: selectedLives > 1
                    ? () {
                        setState(() {
                          selectedLives--;
                        });
                      }
                    : null,
                icon: const Icon(Icons.remove_circle, size: 32),
                color: AppThemes.primaryColor.shade700,
              ),
              const SizedBox(width: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: AppThemes.primaryColor.shade700,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _getLivesDisplayText(selectedLives),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppThemes.primaryColor.shade700,
                      ),
                    ),
                    Text(
                      '$selectedLives points',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              IconButton(
                onPressed: selectedLives < 13
                    ? () {
                        setState(() {
                          selectedLives++;
                        });
                      }
                    : null,
                icon: const Icon(Icons.add_circle, size: 32),
                color: AppThemes.primaryColor.shade700,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _getLivesDescription(selectedLives),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Retourne le texte d'affichage pour le nombre de vies
  String _getLivesDisplayText(int lives) {
    if (lives == 13) return AppStrings.rankKing; // Roi
    if (lives == 12) return AppStrings.rankKnight; // Cavalier
    if (lives == 11) return AppStrings.rankJack; // Valet
    if (lives == 1) return AppStrings.rankAce; // As
    return lives.toString();
  }

  /// Retourne une description pour le nombre de vies
  String _getLivesDescription(int lives) {
    if (lives >= 11) return AppStrings.livesLong;
    if (lives >= 7) return AppStrings.livesBalanced;
    if (lives >= 4) return AppStrings.livesFast;
    return AppStrings.livesVeryFast;
  }
}
