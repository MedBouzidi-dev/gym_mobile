import 'package:flutter/material.dart';

class genderRadio extends StatefulWidget {
  const genderRadio({super.key});

  @override
  State<genderRadio> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<genderRadio> {
  String? selectedLevel;

  @override
  Widget build(BuildContext context) {
    return Column(
     children: [
          Text("Choisir votre niveau"),

          RadioListTile<String>(
            title: const Text("Débutant"),
            value: "Débutant",
            groupValue: selectedLevel,
            onChanged: (value) {
              setState(() => selectedLevel = value!);
            },
          ),

          RadioListTile<String>(
            title: const Text("Intermédiaire"),
            value: "Intermédiaire",
            groupValue: selectedLevel,
            onChanged: (value) {
              setState(() => selectedLevel = value!);
            },
          ),

          RadioListTile<String>(
            title: const Text("Avancé"),
            value: "Avancé",
            groupValue: selectedLevel,
            onChanged: (value) {
              setState(() => selectedLevel = value!);
            },
          ),


     ]
    );
  }
}
