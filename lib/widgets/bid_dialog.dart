import 'package:flutter/material.dart';

// Dialogue pour faire une annonce
class BidDialog extends StatelessWidget {
  final int maxBid;
  final List<int> existingBids;
  final int totalCards;
  final Function(int) onBidSelected;

  const BidDialog({
    super.key,
    required this.maxBid,
    required this.existingBids,
    required this.totalCards,
    required this.onBidSelected,
  });

  @override
  Widget build(BuildContext context) {
    int sumBids = existingBids.fold(0, (a, b) => a + b);

    return AlertDialog(
      title: const Text('Faites votre annonce'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Annonces actuelles: ${existingBids.join(", ")}',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 10),
          const Text(
            'Combien de plis pensez-vous remporter ?',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(maxBid + 1, (index) {
              bool isInvalid = (sumBids + index) == totalCards;
              return ElevatedButton(
                onPressed: isInvalid
                    ? null
                    : () {
                  Navigator.pop(context);
                  onBidSelected(index);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isInvalid ? Colors.grey : Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text('$index'),
              );
            }),
          ),
          if ((sumBids) == totalCards)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'La somme des annonces ne peut pas égaler le total !',
                style: TextStyle(color: Colors.red, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}