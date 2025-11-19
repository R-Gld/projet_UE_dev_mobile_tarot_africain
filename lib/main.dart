import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const TarotAfricainApp());
}

class TarotAfricainApp extends StatelessWidget {
  const TarotAfricainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tarot Africain',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}