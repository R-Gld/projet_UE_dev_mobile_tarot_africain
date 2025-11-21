import 'package:flutter/material.dart';
import '../models/strategy/ai_strategy.dart';

/// Widget pour sélectionner le niveau de difficulté
class DifficultySelector extends StatelessWidget {
  final DifficultyLevel selectedLevel;
  final ValueChanged<DifficultyLevel> onLevelSelected;

  const DifficultySelector({
    super.key,
    required this.selectedLevel,
    required this.onLevelSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Niveau de difficulté',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 20),
        _buildDifficultyButton(
          context,
          level: DifficultyLevel.easy,
          title: 'Facile',
          description: 'Joue aléatoirement',
          icon: Icons.sentiment_very_satisfied,
          color: Colors.green.shade400,
        ),
        const SizedBox(height: 12),
        _buildDifficultyButton(
          context,
          level: DifficultyLevel.hard,
          title: 'Difficile',
          description: 'Compte les cartes',
          icon: Icons.sentiment_neutral,
          color: Colors.orange.shade400,
        ),
        const SizedBox(height: 12),
        _buildDifficultyButton(
          context,
          level: DifficultyLevel.expert,
          title: 'Expert',
          description: 'Stratégie avancée',
          icon: Icons.sentiment_dissatisfied_outlined,
          color: Colors.red.shade400,
        ),
      ],
    );
  }

  /// Construire un bouton de niveau de difficulté
  /// Prends en paramètre le build [context] et les détails du niveau:
  /// - [level]: le niveau de difficulté
  /// - [title]: le titre du niveau
  /// - [description]: la description du niveau
  /// - [icon]: l'icône associée au niveau
  /// - [color]: la couleur associée au niveau
  Widget _buildDifficultyButton(
      BuildContext context, {
        required DifficultyLevel level,
        required String title,
        required String description,
        required IconData icon,
        required Color color,
      }) {
    bool isSelected = selectedLevel == level;

    return InkWell(
      onTap: () => onLevelSelected(level),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withAlpha(230),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(51),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(51),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 32,
                color: color,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: color,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }
}