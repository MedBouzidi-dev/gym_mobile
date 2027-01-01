import 'package:flutter/material.dart';
import 'package:gym_mobile/widget/Button_navig.dart';
import 'package:gym_mobile/widget/button.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey[700],
        title: const Text('Home', style: TextStyle(color: Colors.white)),
        leading: Image.asset('assets/images/logo.png', width: 50, height: 50, errorBuilder: (_, __, ___) => const Icon(Icons.fitness_center, color: Colors.red)),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Button_navig(icon: Icons.fitness_center, txt: 'Workouts', fon: () => Navigator.pushNamed(context, '/workout')),
          const SizedBox(height: 20),
          Mybutton(txt: 'Register', fon: () => Navigator.pushNamed(context, '/inscription')),
        ]),
      ),
    );
  }
}