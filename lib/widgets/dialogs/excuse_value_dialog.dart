import 'package:flutter/material.dart';
import '../../constants/app_strings.dart';

/// Dialogue pour choisir la valeur de l'Excuse (0 ou 22)
/// Appelé lorsque le joueur joue l'Excuse
/// Retourne la valeur choisie via le callback [onValueSelected]
class ExcuseValueDialog extends StatelessWidget {
  final Function(int) onValueSelected;

  const ExcuseValueDialog({super.key, required this.onValueSelected});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.excuseValueTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            AppStrings.excuseValueInstruction,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onValueSelected(0);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        '0',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        AppStrings.excuseLoseTrick,
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onValueSelected(22);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        '22',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        AppStrings.excuseWinTrick,
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
