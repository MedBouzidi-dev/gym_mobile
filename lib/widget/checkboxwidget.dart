import 'package:flutter/material.dart';

class vente extends StatefulWidget {
  const vente({super.key});

  @override
  State<vente> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<vente> {
  bool VenteEnLigne = false;
  bool VenteEnBoutique = false;
  @override
  Widget build(BuildContext context) {
    return Column(
      children:[
        CheckboxListTile(
          title:  Text("Vente en boutique"),
          value: VenteEnBoutique,
          onChanged: (value) {
            setState(() {
            VenteEnBoutique= value!;
            });
            // Handle checkbox change
          },
        ),
        CheckboxListTile(
          title:  Text("Vente en ligne"),
          value: VenteEnLigne,
          onChanged: (value) {
            setState(() {
            VenteEnLigne= value!;
            });
            // Handle checkbox change
          },
        ),

      ]
    );
  }
}