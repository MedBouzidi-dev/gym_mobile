import 'package:flutter/material.dart';
import 'package:gym_mobile/widget/navBar.dart';

class Food extends StatelessWidget {
  const Food({super.key});

  static const tips = <String>[
    'Protein: distribute protein across 3–5 meals.',
    'Hydration: drink regularly before, during and after training.',
    'Recovery: use balanced meals with carbohydrates and vegetables.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[700],
        title: const Text('Nutrition', style: TextStyle(color: Colors.white)),
        leading: Image.asset('assets/images/logo.png', width: 50, height: 50, errorBuilder: (_, __, ___) => const Icon(Icons.fitness_center, color: Colors.red)),
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: navbar(currentIndex: 3, onTap: (_) {}),
      body: ListView(padding: const EdgeInsets.all(16), children: tips.map((tip) => Card(
        color: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.red)),
        child: ListTile(leading: const Icon(Icons.restaurant, color: Colors.red), title: Text(tip, style: const TextStyle(color: Colors.white))),
      )).toList()),
    );
  }
}