import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CSFM Library+ - Accueil'),
        backgroundColor: const Color(0xFF10366B),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Bienvenue ! Espace principal de la bibliothèque.',
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      ),
    );
  }
}
