import 'package:flutter/material.dart';
import 'game_screen.dart';
import '../models/strategy/ai_strategy.dart';
import '../widgets/difficulty_selector.dart';

/// Écran d'accueil pour choisir le nombre de joueurs et la difficulté
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? selectedPlayers;
  DifficultyLevel selectedDifficulty = DifficultyLevel.medium;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade700, Colors.green.shade300],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Tarot Africain',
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
                    'Projet Développement Mobile - Master 1 ISL',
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
                    'Nombre de joueurs',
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
                      _buildPlayerButton(3),
                      const SizedBox(width: 20),
                      _buildPlayerButton(4),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Sélection de la difficulté
                  DifficultySelector(
                    selectedLevel: selectedDifficulty,
                    onLevelSelected: (level) {
                      setState(() {
                        selectedDifficulty = level;
                      });
                    },
                  ),

                  const SizedBox(height: 40),

                  // Bouton Jouer
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: selectedPlayers != null ? 1.0 : 0.5,
                    child: ElevatedButton.icon(
                      onPressed: selectedPlayers != null ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => GameScreen(
                              numberOfPlayers: selectedPlayers!,
                              difficulty: selectedDifficulty,
                            ),
                          ),
                        );
                      } : null,
                      icon: const Icon(Icons.play_arrow, size: 28),
                      label: const Text(
                        'Jouer',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 60,
                          vertical: 20,
                        ),
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.green.shade700,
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

  Widget _buildPlayerButton(int players) {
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
          color: isSelected ? Colors.white : Colors.white.withAlpha(230),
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
              color: Colors.green.shade700,
            ),
            const SizedBox(height: 3),
            Text(
              '$players',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade700,
              ),
            ),
            Text(
              'joueurs',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}